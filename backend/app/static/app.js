const state = { stores: [], equipment: [], toastTimer: null };
const $ = (id) => document.getElementById(id);
const money = (value) => new Intl.NumberFormat("en-EG", {style:"currency",currency:"EGP",maximumFractionDigits:2}).format(Number(value || 0));
const number = (value) => new Intl.NumberFormat("en-US").format(Number(value || 0));
const dateText = (value) => value ? new Date(value).toLocaleString() : "—";

async function api(path, options = {}) {
  const response = await fetch(path, {headers:{"Content-Type":"application/json",...(options.headers||{})},...options});
  const payload = await response.json().catch(() => ({}));
  if (!response.ok) {
    const detail = Array.isArray(payload.detail)
      ? payload.detail.map(item => item.msg || JSON.stringify(item)).join("; ")
      : (payload.detail || payload.message || `Request failed (${response.status})`);
    throw new Error(detail);
  }
  return payload;
}
function toast(message, type="success") {
  const node=$("toast"); node.textContent=message; node.className=`toast show ${type==="error"?"error":""}`;
  clearTimeout(state.toastTimer); state.toastTimer=setTimeout(()=>node.className="toast",3600);
}
function setConnection(online) {
  document.querySelector(".status-dot").classList.toggle("online",online);
  $("connectionText").textContent=online?"Database connected":"Database unavailable";
}
function setPage(page) {
  document.querySelectorAll(".nav-item").forEach(b=>b.classList.toggle("active",b.dataset.page===page));
  document.querySelectorAll(".page").forEach(p=>p.classList.toggle("active",p.id===`page-${page}`));
  $("pageTitle").textContent=({overview:"Overview",inventory:"Inventory",transfers:"Transfers",history:"Stock history"})[page]||"Overview";
  if(page==="inventory") loadInventory().catch(e=>toast(e.message,"error"));
  if(page==="transfers") loadTransfers().catch(e=>toast(e.message,"error"));
  if(page==="history") loadHistory().catch(e=>toast(e.message,"error"));
}
function escapeHtml(value) {
  return String(value??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#039;"})[c]);
}
function fillSelect(id,items,valueKey,labelKey,firstLabel=null) {
  const select=$(id); if(!select)return; const previous=select.value;
  select.innerHTML=(firstLabel?`<option value="">${firstLabel}</option>`:"")+items.map(x=>`<option value="${x[valueKey]}">${escapeHtml(x[labelKey])}</option>`).join("");
  if(previous&&[...select.options].some(o=>o.value===previous))select.value=previous;
}
async function loadOptions() {
  const [stores,equipment]=await Promise.all([api("/api/stores"),api("/api/equipment")]); state.stores=stores;state.equipment=equipment;
  fillSelect("inventoryStoreFilter",stores,"store_id","store_name","All stores");
  fillSelect("inventoryEquipmentFilter",equipment,"equipment_id","equipment_name","All equipment");
  fillSelect("cartonStore",stores,"store_id","store_name");fillSelect("cartonEquipment",equipment,"equipment_id","equipment_name");
  fillSelect("transferEquipment",equipment,"equipment_id","equipment_name");fillSelect("sourceStore",stores,"store_id","store_name");fillSelect("destinationStore",stores,"store_id","store_name");
}
async function loadDashboard() {
  const [summary,values,transfers]=await Promise.all([api("/api/dashboard"),api("/api/analytics/store-values"),api("/api/transfers")]);
  $("storeCount").textContent=number(summary.store_count);$("equipmentCount").textContent=number(summary.equipment_count);
  $("totalUnits").textContent=number(summary.total_units);$("inventoryValue").textContent=money(summary.inventory_value);
  renderStoreValues(values);renderTransfers(transfers.slice(0,6),"recentTransfersBody");
}
function renderStoreValues(rows) {
  const host=$("storeValueBars");if(!rows.length){host.innerHTML='<div class="empty-state">No store values to display.</div>';return;}
  const max=Math.max(...rows.map(r=>Number(r.inventory_value||0)),1);
  host.innerHTML=rows.map(r=>`<div class="bar-row"><span class="bar-name" title="${escapeHtml(r.store_name)}">${escapeHtml(r.store_name)}</span><div class="bar-track"><div class="bar-fill" style="width:${Math.max(2,Number(r.inventory_value||0)/max*100)}%"></div></div><span class="bar-value">${money(r.inventory_value)}</span></div>`).join("");
}
function renderTransfers(rows,targetId="transfersBody") {
  const host=$(targetId);if(!rows.length){host.innerHTML='<tr><td colspan="6" class="empty-cell">No transfer records yet.</td></tr>';return;}
  host.innerHTML=rows.map(r=>`<tr><td><strong>#${r.transfer_id}</strong></td><td>${escapeHtml(r.equipment_name)}</td><td>${escapeHtml(r.source_store)}</td><td>${escapeHtml(r.destination_store)}</td><td><span class="quantity-pill">${number(r.quantity)}</span></td><td>${dateText(r.created_at)}</td></tr>`).join("");
}
async function loadInventory() {
  const params=new URLSearchParams(),store=$("inventoryStoreFilter").value,equipment=$("inventoryEquipmentFilter").value;
  if(store)params.set("store_id",store);if(equipment)params.set("equipment_id",equipment);
  const rows=await api(`/api/inventory?${params.toString()}`),host=$("inventoryBody");
  if(!rows.length){host.innerHTML='<tr><td colspan="5" class="empty-cell">No matching inventory rows.</td></tr>';return;}
  host.innerHTML=rows.map(r=>`<tr><td><strong>${escapeHtml(r.store_name)}</strong><br><small>#${r.store_id}</small></td><td>${escapeHtml(r.equipment_name)}<br><small>#${r.equipment_id}</small></td><td><span class="quantity-pill">${number(r.quantity)}</span></td><td>${money(r.unit_cost)}</td><td><strong>${money(r.stock_value)}</strong></td></tr>`).join("");
}
async function loadTransfers(){renderTransfers(await api("/api/transfers"));}
async function loadHistory(){
  const rows=await api("/api/history"),host=$("historyBody");if(!rows.length){host.innerHTML='<tr><td colspan="7" class="empty-cell">No stock changes recorded yet.</td></tr>';return;}
  host.innerHTML=rows.map(r=>{const delta=Number(r.quantity_delta||0),sign=delta>0?"+":"";return `<tr><td><strong>#${r.history_id}</strong></td><td>${escapeHtml(r.store_name)}</td><td>${escapeHtml(r.equipment_name)}</td><td>${number(r.old_quantity)}</td><td>${number(r.new_quantity)}</td><td><span class="quantity-pill">${sign}${number(delta)}</span></td><td>${dateText(r.changed_at)}</td></tr>`;}).join("");
}
async function refreshAll() {
  try {
    await loadOptions();
    await loadDashboard();
    setConnection(true);
    return true;
  } catch (error) {
    setConnection(false);
    for (const id of ["storeCount","equipmentCount","totalUnits","inventoryValue"]) $(id).textContent="—";
    $("storeValueBars").textContent="Store values unavailable.";
    $("recentTransfersBody").innerHTML='<tr><td colspan="6" class="empty-cell">Transfers unavailable.</td></tr>';
    toast(error.message,"error");
    return false;
  }
}

document.querySelectorAll(".nav-item").forEach(b=>b.addEventListener("click",()=>setPage(b.dataset.page)));
document.querySelectorAll("[data-go]").forEach(b=>b.addEventListener("click",()=>setPage(b.dataset.go)));
$("todayLabel").textContent=new Date().toLocaleDateString(undefined,{weekday:"short",day:"numeric",month:"short",year:"numeric"});
$("refreshButton").addEventListener("click",async()=>{if(await refreshAll())toast("Dashboard refreshed.");});
$("applyInventoryFilters").addEventListener("click",()=>loadInventory().catch(e=>toast(e.message,"error")));
$("clearInventoryFilters").addEventListener("click",()=>{$("inventoryStoreFilter").value="";$("inventoryEquipmentFilter").value="";loadInventory().catch(e=>toast(e.message,"error"));});
$("cartonForm").addEventListener("submit",async e=>{e.preventDefault();const payload={store_id:Number($("cartonStore").value),equipment_id:Number($("cartonEquipment").value),carton_count:Number($("cartonCount").value)};try{const r=await api("/api/inventory/add-cartons",{method:"POST",body:JSON.stringify(payload)});toast(`${r.message} ${number(r.units_added)} units added.`);await refreshAll();await loadInventory();await loadHistory();$("cartonForm").reset();}catch(err){toast(err.message,"error");}});
$("transferForm").addEventListener("submit",async e=>{e.preventDefault();const payload={equipment_id:Number($("transferEquipment").value),source_store_id:Number($("sourceStore").value),destination_store_id:Number($("destinationStore").value),quantity:Number($("transferQuantity").value)};try{const r=await api("/api/transfers",{method:"POST",body:JSON.stringify(payload)});toast(r.message);$("transferQuantity").value="";await refreshAll();await loadTransfers();await loadHistory();}catch(err){toast(err.message,"error");}});
refreshAll();
