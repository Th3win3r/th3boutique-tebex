let currentCategory = 'vehicules';
let categories = [];
let items = {};
let currentCredits = 0;
let isInitialized = false;
let purchaseHistory = [];
let isAdmin = false;

function createItemCard(item, category) {
    const card = document.createElement('div');
    card.className = 'item-card';
    
    const tagsHtml = item.tags.map(tag => {
        const className = tag.toLowerCase().replace(' ', '-');
        return `<span class="tag tag-${className}">${tag}</span>`;
    }).join('');
    

    let actionButton = '';
    if (category === 'vehicules') {
        actionButton = `<button class="preview-btn" data-vehicle="${item.spawnName}">Prévisualiser</button>`;
    } else if (category === 'packs') {
        actionButton = `<button class="preview-btn">Prévisualiser</button>`;
    } else if (category === 'admin') {
        if (item.adminAction === 'add') {
            actionButton = `<button class="buy-btn admin-action" data-action="${item.adminAction}">Ajouter</button>`;
        } else if (item.adminAction === 'remove') {
            actionButton = `<button class="buy-btn admin-action" data-action="${item.adminAction}">Retirer</button>`;
        } else if (item.adminAction === 'vip') {
            actionButton = `<button class="buy-btn admin-action" data-action="vip">Gérer VIP</button>`;
        }
    } else if (category === 'vip') {
        actionButton = `<button class="buy-btn vip-redeem-btn" data-spawn="${item.spawnName}">Utiliser un code</button>`;
    } else {
        actionButton = `<button class="buy-btn" data-item="${item.spawnName}">ACHETER</button>`;
    }
    
    // Sélecteur de couleur pour les armes avec variantes
    let colorSelectorHtml = '';
    if (category === 'weapons' && item.colors && item.colors.length > 0) {
        const swatches = item.colors.map((c, i) =>
            `<button class="color-swatch${i === 0 ? ' active' : ''}"
                data-tint="${c.tint ?? 0}"
                data-spawn="${c.spawnName || item.spawnName}"
                data-label="${c.label}"
                style="background:${c.hex};"
                title="${c.label}"></button>`
        ).join('');
        colorSelectorHtml = `
            <div class="weapon-color-selector">
                <span class="color-selector-label">Couleur : <strong class="color-current-label">${item.colors[0].label}</strong></span>
                <div class="color-swatches">${swatches}</div>
            </div>`;
    }

    card.innerHTML = `
        <div class="vehicle-image">
            <img src="${item.image}" alt="${item.name}">
            <div class="vehicle-tags">
                ${tagsHtml}
            </div>
        </div>
        <div class="vehicle-info">
            <div class="vehicle-name">${item.name}</div>
            <div class="vehicle-description">${item.description || ''}</div>
            ${colorSelectorHtml}
            <div class="vehicle-controls">
                ${category !== 'admin' ? `
                <div class="quantity-control">
                    <button class="quantity-btn decrease">◀</button>
                    <input type="text" class="quantity" value="1" readonly>
                    <button class="quantity-btn increase">▶</button>
                </div>
                <div class="price">
                    <i class="fas fa-gem"></i>
                    <span>${item.price || 0}</span>
                </div>` : ''}
                ${actionButton}
            </div>
        </div>
    `;

    // Initialisation des swatches de couleur
    if (category === 'weapons' && item.colors && item.colors.length > 0) {
        const swatchBtns   = card.querySelectorAll('.color-swatch');
        const currentLabel = card.querySelector('.color-current-label');
        const buyBtn       = card.querySelector('.buy-btn');

        swatchBtns.forEach(btn => {
            btn.addEventListener('click', function() {
                swatchBtns.forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                if (currentLabel) currentLabel.textContent = this.dataset.label;
                if (buyBtn) {
                    buyBtn.dataset.item = this.dataset.spawn;
                    buyBtn.dataset.tint = this.dataset.tint;
                }
            });
        });

        // Initialiser avec la première couleur
        if (buyBtn) {
            buyBtn.dataset.item = item.colors[0].spawnName || item.spawnName;
            buyBtn.dataset.tint = item.colors[0].tint ?? 0;
        }
    }

    if (category === 'packs') {
        const previewBtn = card.querySelector('.preview-btn');
        previewBtn.onclick = () => showPackPreview(item);
    }


    if (category === 'caisses') {
        const buyBtn = card.querySelector('.buy-btn');
        if (buyBtn) {
            buyBtn.textContent = 'Prévisualiser';
            buyBtn.onclick = () => showCasePreview(item);
        }
    }
    

    if (category === 'admin') {
        const adminBtn = card.querySelector('.admin-action');
        if (adminBtn) {
            adminBtn.onclick = () => {
                if (item.adminAction === 'add') {
                    showAdminModal('add');
                } else if (item.adminAction === 'remove') {
                    showAdminModal('remove');
                } else if (item.adminAction === 'vip') {
                    showVipAdminModal();
                }
            };
        }
    }

    if (category === 'vip') {
        const redeemBtn = card.querySelector('.vip-redeem-btn');
        if (redeemBtn) {
            redeemBtn.onclick = () => showVipRedeemModal(item);
        }
    }

    return card;
}


function createHistoryCard(item) {
    const card = document.createElement('div');
    card.className = 'vehicle-card';
    
    const purchaseDate = new Date(item.purchase_date);
    const formattedDate = purchaseDate.toLocaleDateString('fr-FR', {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
    });
    
    card.innerHTML = `
        <div class="vehicle-image">
            <img src="${findItemImage(item.item_name)}" alt="${item.item_label}">
        </div>
        <div class="vehicle-info">
            <div class="vehicle-name">${item.item_label}</div>
            <div class="vehicle-controls">
                <div class="price">
                    <i class="fas fa-gem"></i>
                    <span>${item.price}</span>
                </div>
                <div class="purchase-date">
                    Acheté le ${formattedDate}
                </div>
            </div>
        </div>
    `;
    
    return card;
}


function findItemImage(itemName) {
    for (const category in items) {
        const item = items[category].find(i => i.spawnName === itemName);
        if (item) {
            return item.image;
        }
    }
    return 'default-image.jpg';
}

function cleanupUI() {
    const sidebar = document.querySelector('.sidebar');
    const logo = sidebar.querySelector('.logo');
    const footer = sidebar.querySelector('.footer');
    while (logo.nextElementSibling && logo.nextElementSibling !== footer) {
        sidebar.removeChild(logo.nextElementSibling);
    }
    const container = document.querySelector('.vehicles-grid');
    container.innerHTML = '';
    currentCategory = 'vehicules';
}

function updateDisplay() {
    const grid = document.querySelector('.vehicles-grid');
    grid.innerHTML = '';
    
    const activeTab = document.querySelector('.tab.active').dataset.tab;
    
    if (activeTab === 'history') {
        if (purchaseHistory.length === 0) {
            const emptyMessage = document.createElement('div');
            emptyMessage.className = 'empty-history';
            emptyMessage.innerHTML = `
                <i class="fas fa-history"></i>
                <span>Historique d'achat vide</span>
            `;
            grid.appendChild(emptyMessage);
        } else {
            purchaseHistory.forEach(item => {
                grid.appendChild(createHistoryCard(item));
            });
        }
    } else if (activeTab === 'shop') {
        if (items[currentCategory]) {
            items[currentCategory].forEach(item => {
                grid.appendChild(createItemCard(item, currentCategory));
            });
        }
    } else if (activeTab === 'inventory') {
        loadPendingItems();
    }
    
    initializeEventListeners();
}

function initializeEventListeners() {
    document.querySelectorAll('.quantity-btn').forEach(button => {
        button.addEventListener('click', function() {
            const input = this.parentNode.querySelector('.quantity');
            let value = parseInt(input.value);
            
            if (this.classList.contains('increase') && value < 99) {
                input.value = value + 1;
            } else if (this.classList.contains('decrease') && value > 1) {
                input.value = value - 1;
            }
        });
    });
    document.querySelectorAll('.preview-btn').forEach(button => {
        button.addEventListener('click', function() {
            const vehicleName = this.dataset.vehicle;
            if (vehicleName) {
                fetch(`https://${GetParentResourceName()}/previewVehicle`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify({
                        vehicle: vehicleName
                    })
                });
            }
        });
    });
    document.querySelectorAll('.buy-btn').forEach(button => {
        button.addEventListener('click', function() {
            if (this.classList.contains('admin-action')) {
                const action = this.dataset.action;
                if (action === 'add') {
                    showAdminModal('add');
                } else if (action === 'remove') {
                    showAdminModal('remove');
                }
                return;
            }
            const itemName = this.dataset.item;
            const quantity = parseInt(this.closest('.vehicle-controls').querySelector('.quantity').value);
            
            if (!itemName) {
                console.error('Item name is missing');
                return;
            }

            if (!currentCategory) {
                console.error('Category is missing');
                return;
            }

            fetch(`https://${GetParentResourceName()}/buyItem`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    itemName: itemName,
                    quantity: quantity,
                    category: currentCategory,
                    tint: parseInt(this.dataset.tint ?? -1)
                })
            }).then(response => {
                if (!response.ok) {
                    throw new Error('Network response was not ok');
                }
                return response.json();
            }).then(data => {
                if (data.success) {
                    if (data.credits !== undefined) {
                        updateCredits(data.credits);
                    }
                } else {
                    console.error('Purchase failed:', data.message);
                }
            }).catch(error => {
                console.error('Error during purchase:', error);
            });
        });
    });
}

function initializeNavigation() {
    if (isInitialized) return;
    
    const sidebar = document.querySelector('.sidebar');
    const navContent = categories.map(category => {
        if (category.adminOnly && !isAdmin) {
            return '';
        }
        
        return `
            <a href="#" class="nav-item" data-category="${category.id}">
                <i class="fas ${category.icon}"></i>
                ${category.label}
            </a>
        `;
    }).join('');
    const logo = sidebar.querySelector('.logo');
    logo.insertAdjacentHTML('afterend', navContent);
    document.querySelectorAll('.nav-item').forEach(item => {
        item.addEventListener('click', function(e) {
            e.preventDefault();
            const categoryId = this.dataset.category;
            document.querySelectorAll('.nav-item').forEach(navItem => {
                navItem.classList.remove('active');
            });
            this.classList.add('active');
            
            currentCategory = categoryId;
            updateDisplay();
        });
    });
    isInitialized = true;
    const firstCategory = document.querySelector('.nav-item');
    if (firstCategory) {
        firstCategory.classList.add('active');
    }
}

function closeMenu() {
    cleanupUI();
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST'
    });
}

function initializeUI() {
    document.querySelectorAll('.tab').forEach(tab => {
        tab.addEventListener('click', function() {
            document.querySelector('.tab.active').classList.remove('active');
            this.classList.add('active');
            updateDisplay();
        });
    });

    document.querySelector('.tab-close').addEventListener('click', closeMenu);

    document.addEventListener('keydown', function(event) {
        if (event.key === 'Escape') {
            closeMenu();
        }
    });
}

window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch (data.type) {
        case 'show':
            document.body.style.display = 'block';
            break;
            
        case 'hide':
            document.body.style.display = 'none';
            cleanupUI();
            isInitialized = false; 
            break;
            
        case 'updateCredits':
            currentCredits = data.credits;
            document.querySelector('.footer span').textContent = data.credits;
            break;
            
        case 'updateUserInfo':
            document.querySelector('.user-id').textContent = `ID - ${data.identifier}`;
            document.querySelector('.user-name').textContent = data.name;
            break;
            
        case 'initializeData':
            categories = data.categories;
            items = data.items;
            isAdmin = data.isAdmin;
            cleanupUI();
            initializeNavigation();
            updateDisplay();
            break;
            
        case 'updatePurchaseHistory':
            purchaseHistory = data.history;
            if (document.querySelector('.tab.active').dataset.tab === 'history') {
                updateDisplay();
            }
            break;
            
        case 'updatePendingItemCount':
            const inventoryTab = document.querySelector('.tab[data-tab="inventory"]');
            if (inventoryTab) {
                inventoryTab.textContent = `Inventaire (${data.count})`;
            }
            break;
            
        case 'updateAdminStatus':
            isAdmin = data.isAdmin;
            cleanupUI();
            initializeNavigation();
            updateDisplay();
            break;
    }
});

document.addEventListener('DOMContentLoaded', initializeUI);
document.addEventListener('contextmenu', function(e) {
    e.preventDefault();
});

// ══════════════════════════════════════════════════════════════════
// SYSTÈME VIP — Modale joueur (utiliser un code)
// ══════════════════════════════════════════════════════════════════
function showVipRedeemModal(vipItem) {
    let modal = document.querySelector('.vip-redeem-modal');
    if (!modal) {
        modal = document.createElement('div');
        modal.className = 'vip-redeem-modal admin-modal';
        modal.style.display = 'none';
        modal.innerHTML = `
            <div class="admin-modal-content">
                <div class="admin-modal-header">
                    <h2 class="admin-modal-title">👑 Activer un Pass VIP</h2>
                    <button class="close-admin-modal close-vip-redeem">×</button>
                </div>
                <div class="admin-modal-body">
                    <div class="admin-input-group">
                        <label>Code VIP</label>
                        <input type="text" id="vip-code-input" placeholder="XXXX-XXXX-XXXX" maxlength="14" style="text-transform:uppercase;letter-spacing:2px;">
                    </div>
                    <div id="vip-redeem-feedback" style="margin-top:8px;font-size:11px;letter-spacing:1px;min-height:18px;"></div>
                </div>
                <div class="admin-modal-footer">
                    <button class="admin-cancel-btn close-vip-redeem">Annuler</button>
                    <button class="admin-confirm-btn" id="vip-redeem-confirm-btn">Activer</button>
                </div>
            </div>
        `;
        document.body.appendChild(modal);
        modal.querySelectorAll('.close-vip-redeem').forEach(btn => {
            btn.addEventListener('click', () => { modal.style.display = 'none'; });
        });

        // Auto-format XXXX-XXXX-XXXX
        const input = modal.querySelector('#vip-code-input');
        input.addEventListener('input', function() {
            let val = this.value.replace(/[^A-Z0-9]/g, '').substring(0, 12);
            let formatted = '';
            for (let i = 0; i < val.length; i++) {
                if (i === 4 || i === 8) formatted += '-';
                formatted += val[i];
            }
            this.value = formatted;
        });
    }

    const feedback = modal.querySelector('#vip-redeem-feedback');
    feedback.textContent = '';
    modal.querySelector('#vip-code-input').value = '';

    const confirmBtn = modal.querySelector('#vip-redeem-confirm-btn');
    confirmBtn.onclick = function() {
        const code = modal.querySelector('#vip-code-input').value.trim();
        if (code.length < 14) {
            feedback.style.color = '#c0392b';
            feedback.textContent = 'Code invalide (format : XXXX-XXXX-XXXX)';
            return;
        }
        confirmBtn.disabled = true;
        feedback.style.color = 'var(--gold)';
        feedback.textContent = 'Vérification...';

        fetch(`https://${GetParentResourceName()}/redeemVipCode`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ code: code })
        }).then(r => r.json()).then(data => {
            confirmBtn.disabled = false;
            if (data.success) {
                feedback.style.color = '#27ae60';
                feedback.textContent = '✓ ' + data.message;
                fetch(`https://${GetParentResourceName()}/showNotification`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ message: '~g~' + data.message })
                });
                setTimeout(() => { modal.style.display = 'none'; }, 2000);
            } else {
                feedback.style.color = '#c0392b';
                feedback.textContent = '✗ ' + data.message;
            }
        }).catch(() => {
            confirmBtn.disabled = false;
            feedback.style.color = '#c0392b';
            feedback.textContent = 'Erreur de connexion';
        });
    };

    modal.style.display = 'flex';
}

// ══════════════════════════════════════════════════════════════════
// SYSTÈME VIP — Panel admin (style identique à showAdminModal)
// ══════════════════════════════════════════════════════════════════
const VIP_LEVELS = ['vip_signature', 'vip_prestige', 'vip_royal'];
const VIP_LABELS = { vip_signature: 'VIP Signature', vip_prestige: 'VIP Prestige', vip_royal: 'VIP Royal' };
const VIP_DURATIONS = [
    { label: 'Permanent', value: 0 },
    { label: '7 jours',   value: 7 },
    { label: '15 jours',  value: 15 },
    { label: '30 jours',  value: 30 },
    { label: '60 jours',  value: 60 },
    { label: '90 jours',  value: 90 },
];

const SELECT_STYLE = `width:100%;padding:10px 14px;background:rgba(201,168,76,0.05);
    border:1px solid var(--border-gold);border-radius:1px;color:var(--cream);
    font-size:13px;font-family:'Tenor Sans',sans-serif;outline:none;cursor:pointer;`;

function showVipAdminModal() {
    if (!document.querySelector('.vip-admin-modal')) {
        const modal = document.createElement('div');
        modal.className = 'vip-admin-modal admin-modal';
        modal.style.display = 'none';
        modal.innerHTML = `
            <div class="admin-modal-content" style="width:520px;">
                <div class="admin-modal-header">
                    <h2 class="admin-modal-title">👑 Gestion VIP</h2>
                    <button class="close-admin-modal close-vip-admin">×</button>
                </div>

                <!-- Barre d'onglets -->
                <div style="display:flex;border-bottom:1px solid var(--border-gold);background:rgba(201,168,76,0.03);">
                    <button class="vip-tab-btn" data-vtab="grant"
                        style="flex:1;padding:12px 0;background:none;border:none;border-bottom:2px solid var(--gold);
                               color:var(--gold-light);font-size:9px;letter-spacing:2px;text-transform:uppercase;
                               font-family:'Tenor Sans',sans-serif;cursor:pointer;transition:all .2s;">
                        Attribuer
                    </button>
                    <button class="vip-tab-btn" data-vtab="code"
                        style="flex:1;padding:12px 0;background:none;border:none;border-bottom:2px solid transparent;
                               color:var(--text-dim);font-size:9px;letter-spacing:2px;text-transform:uppercase;
                               font-family:'Tenor Sans',sans-serif;cursor:pointer;transition:all .2s;">
                        Générer code
                    </button>
                    <button class="vip-tab-btn" data-vtab="list"
                        style="flex:1;padding:12px 0;background:none;border:none;border-bottom:2px solid transparent;
                               color:var(--text-dim);font-size:9px;letter-spacing:2px;text-transform:uppercase;
                               font-family:'Tenor Sans',sans-serif;cursor:pointer;transition:all .2s;">
                        VIP actifs
                    </button>
                    <button class="vip-tab-btn" data-vtab="codes"
                        style="flex:1;padding:12px 0;background:none;border:none;border-bottom:2px solid transparent;
                               color:var(--text-dim);font-size:9px;letter-spacing:2px;text-transform:uppercase;
                               font-family:'Tenor Sans',sans-serif;cursor:pointer;transition:all .2s;">
                        Codes générés
                    </button>
                </div>

                <!-- Tab : Attribuer directement -->
                <div class="vip-panel admin-modal-body" id="vtab-grant">
                    <div class="admin-input-group">
                        <label>ID du joueur (doit être connecté)</label>
                        <input type="number" id="vip-grant-id" placeholder="Entrez l'ID du joueur" min="1">
                    </div>
                    <div class="admin-input-group">
                        <label>Niveau VIP</label>
                        <select id="vip-grant-level" style="${SELECT_STYLE}">
                            ${VIP_LEVELS.map(l => `<option value="${l}">${VIP_LABELS[l]}</option>`).join('')}
                        </select>
                    </div>
                    <div class="admin-input-group">
                        <label>Durée</label>
                        <select id="vip-grant-duration" style="${SELECT_STYLE}">
                            ${VIP_DURATIONS.map(d => `<option value="${d.value}">${d.label}</option>`).join('')}
                        </select>
                    </div>
                    <div id="vip-grant-feedback" style="min-height:18px;font-size:11px;letter-spacing:1px;margin-top:2px;"></div>
                </div>

                <!-- Tab : Générer un code -->
                <div class="vip-panel admin-modal-body" id="vtab-code" style="display:none;">
                    <div class="admin-input-group">
                        <label>Niveau VIP du code</label>
                        <select id="vip-code-level" style="${SELECT_STYLE}">
                            ${VIP_LEVELS.map(l => `<option value="${l}">${VIP_LABELS[l]}</option>`).join('')}
                        </select>
                    </div>
                    <div class="admin-input-group">
                        <label>Durée</label>
                        <select id="vip-code-duration" style="${SELECT_STYLE}">
                            ${VIP_DURATIONS.map(d => `<option value="${d.value}">${d.label}</option>`).join('')}
                        </select>
                    </div>
                    <div id="vip-code-result"
                        style="display:none;align-items:center;gap:12px;padding:14px;margin-bottom:8px;
                               background:rgba(201,168,76,0.07);border:1px solid var(--border-gold);border-radius:1px;">
                        <span id="vip-code-display-text"
                            style="font-family:'Cormorant Garamond',serif;font-size:22px;font-weight:700;
                                   letter-spacing:4px;color:var(--gold-light);flex:1;text-align:center;"></span>
                        <button class="vip-copy-btn admin-confirm-btn" style="padding:8px 14px;font-size:9px;">📋 Copier</button>
                    </div>
                    <div id="vip-code-feedback" style="min-height:18px;font-size:11px;letter-spacing:1px;margin-top:2px;"></div>
                </div>

                <!-- Tab : VIP actifs -->
                <div class="vip-panel admin-modal-body" id="vtab-list" style="display:none;">
                    <div id="vip-list-container"
                        style="max-height:240px;overflow-y:auto;display:flex;flex-direction:column;gap:6px;">
                        <span style="color:var(--text-dim);font-size:11px;letter-spacing:1px;">Cliquez sur Actualiser</span>
                    </div>
                </div>

                <!-- Tab : Codes générés -->
                <div class="vip-panel admin-modal-body" id="vtab-codes" style="display:none;">
                    <div id="vip-codes-container"
                        style="max-height:240px;overflow-y:auto;display:flex;flex-direction:column;gap:6px;">
                        <span style="color:var(--text-dim);font-size:11px;letter-spacing:1px;">Cliquez sur Actualiser</span>
                    </div>
                </div>

                <!-- Footer -->
                <div class="admin-modal-footer">
                    <button class="admin-cancel-btn close-vip-admin">Fermer</button>
                    <button class="admin-confirm-btn" id="vip-action-btn">Attribuer le VIP</button>
                </div>
            </div>
        `;
        document.body.appendChild(modal);

        // ── Fermeture ────────────────────────────────────────────────
        modal.querySelectorAll('.close-vip-admin').forEach(btn =>
            btn.addEventListener('click', () => { modal.style.display = 'none'; })
        );

        // ── Gestion des onglets ──────────────────────────────────────
        const actionBtn = modal.querySelector('#vip-action-btn');
        const TAB_LABELS = {
            grant: 'Attribuer le VIP',
            code:  'Générer le code',
            list:  'Actualiser',
            codes: 'Actualiser',
        };

        modal.querySelectorAll('.vip-tab-btn').forEach(tab => {
            tab.addEventListener('click', function() {
                modal.querySelectorAll('.vip-tab-btn').forEach(t => {
                    t.style.borderBottomColor = 'transparent';
                    t.style.color = 'var(--text-dim)';
                });
                modal.querySelectorAll('.vip-panel').forEach(p => p.style.display = 'none');
                this.style.borderBottomColor = 'var(--gold)';
                this.style.color = 'var(--gold-light)';
                modal.querySelector('#vtab-' + this.dataset.vtab).style.display = 'block';
                actionBtn.textContent = TAB_LABELS[this.dataset.vtab] || 'OK';
                actionBtn._vtab = this.dataset.vtab;
            });
        });

        // ── Bouton d'action principal ────────────────────────────────
        actionBtn._vtab = 'grant';
        actionBtn.addEventListener('click', function() {
            const vtab = this._vtab;

            if (vtab === 'grant') {
                const targetId = modal.querySelector('#vip-grant-id').value;
                const level    = modal.querySelector('#vip-grant-level').value;
                const duration = modal.querySelector('#vip-grant-duration').value;
                const feedback = modal.querySelector('#vip-grant-feedback');
                if (!targetId) {
                    feedback.style.color = '#c0392b';
                    feedback.textContent = 'ID du joueur manquant';
                    return;
                }
                this.disabled = true;
                feedback.style.color = 'var(--gold)';
                feedback.textContent = 'Attribution en cours...';
                fetch(`https://${GetParentResourceName()}/adminGrantVip`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ targetId: parseInt(targetId), vipLevel: level, durationDays: parseInt(duration) })
                }).then(r => r.json()).then(data => {
                    this.disabled = false;
                    feedback.style.color = data.success ? '#27ae60' : '#c0392b';
                    feedback.textContent = (data.success ? '✓ ' : '✗ ') + data.message;
                    if (data.success) modal.querySelector('#vip-grant-id').value = '';
                }).catch(() => {
                    this.disabled = false;
                    feedback.style.color = '#c0392b';
                    feedback.textContent = 'Erreur de connexion';
                });

            } else if (vtab === 'code') {
                const level    = modal.querySelector('#vip-code-level').value;
                const duration = modal.querySelector('#vip-code-duration').value;
                const feedback = modal.querySelector('#vip-code-feedback');
                const result   = modal.querySelector('#vip-code-result');
                this.disabled = true;
                feedback.textContent = '';
                result.style.display = 'none';
                fetch(`https://${GetParentResourceName()}/adminGenerateVipCode`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ vipLevel: level, durationDays: parseInt(duration) })
                }).then(r => r.json()).then(data => {
                    this.disabled = false;
                    if (data.success) {
                        result.style.display = 'flex';
                        modal.querySelector('#vip-code-display-text').textContent = data.code;
                        feedback.style.color = '#27ae60';
                        feedback.textContent = '✓ Code généré avec succès';
                    } else {
                        feedback.style.color = '#c0392b';
                        feedback.textContent = '✗ ' + data.message;
                    }
                }).catch(() => {
                    this.disabled = false;
                    feedback.style.color = '#c0392b';
                    feedback.textContent = 'Erreur de connexion';
                });

            } else if (vtab === 'list') {
                _vipRefreshList(modal);

            } else if (vtab === 'codes') {
                _vipRefreshCodes(modal);
            }
        });

        // ── Copier le code généré ────────────────────────────────────
        modal.querySelector('.vip-copy-btn').addEventListener('click', function() {
            const code = modal.querySelector('#vip-code-display-text').textContent;
            navigator.clipboard?.writeText(code).then(() => {
                const orig = this.textContent;
                this.textContent = '✓ Copié !';
                setTimeout(() => { this.textContent = orig; }, 2000);
            });
        });
    }

    // ── Reset à chaque ouverture → onglet "Attribuer" ───────────────
    const modal = document.querySelector('.vip-admin-modal');
    modal.querySelectorAll('.vip-tab-btn').forEach((t, i) => {
        t.style.borderBottomColor = i === 0 ? 'var(--gold)' : 'transparent';
        t.style.color = i === 0 ? 'var(--gold-light)' : 'var(--text-dim)';
    });
    modal.querySelectorAll('.vip-panel').forEach((p, i) => {
        p.style.display = i === 0 ? 'block' : 'none';
    });
    const actionBtn = modal.querySelector('#vip-action-btn');
    actionBtn.textContent = 'Attribuer le VIP';
    actionBtn._vtab = 'grant';
    modal.querySelector('#vip-grant-feedback').textContent = '';
    modal.querySelector('#vip-code-feedback').textContent = '';
    modal.querySelector('#vip-code-result').style.display = 'none';

    modal.style.display = 'flex';
}

// ── Helpers liste VIP / codes ────────────────────────────────────────
function _vipRefreshList(modal) {
    const container = modal.querySelector('#vip-list-container');
    container.innerHTML = '<span style="color:var(--gold);font-size:11px;letter-spacing:1px;">Chargement...</span>';
    fetch(`https://${GetParentResourceName()}/adminGetAllVips`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({})
    }).then(r => r.json()).then(list => {
        if (!list || list.length === 0) {
            container.innerHTML = '<span style="color:var(--text-dim);font-size:11px;letter-spacing:1px;">Aucun VIP actif</span>';
            return;
        }
        container.innerHTML = list.map(v => `
            <div style="display:flex;align-items:center;justify-content:space-between;padding:10px 14px;
                        background:rgba(201,168,76,0.05);border:1px solid var(--border-gold);border-radius:1px;">
                <div style="display:flex;flex-direction:column;gap:3px;">
                    <span style="font-size:11px;color:var(--cream);letter-spacing:1px;">${v.identifier}</span>
                    <span style="font-size:10px;color:var(--gold);letter-spacing:1px;">${VIP_LABELS[v.vip_level] || v.vip_level}</span>
                    <span style="font-size:10px;color:var(--text-dim);">${v.expires_at ? '⏳ ' + new Date(v.expires_at).toLocaleDateString('fr-FR') : '♾ Permanent'}</span>
                </div>
                <button class="admin-cancel-btn vip-revoke-btn" data-identifier="${v.identifier}"
                    style="font-size:9px;padding:6px 12px;border-color:rgba(192,57,43,0.4);color:rgba(192,57,43,0.9);">
                    Révoquer
                </button>
            </div>
        `).join('');
        container.querySelectorAll('.vip-revoke-btn').forEach(btn => {
            btn.addEventListener('click', function() {
                const id = this.dataset.identifier;
                this.disabled = true;
                this.textContent = '...';
                fetch(`https://${GetParentResourceName()}/adminRevokeVip`, {
                    method: 'POST', headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ targetIdentifier: id })
                }).then(r => r.json()).then(data => {
                    if (data.success) this.closest('div[style]').remove();
                    else { this.disabled = false; this.textContent = 'Révoquer'; }
                });
            });
        });
    });
}

function _vipRefreshCodes(modal) {
    const container = modal.querySelector('#vip-codes-container');
    container.innerHTML = '<span style="color:var(--gold);font-size:11px;letter-spacing:1px;">Chargement...</span>';
    fetch(`https://${GetParentResourceName()}/adminGetAllCodes`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({})
    }).then(r => r.json()).then(list => {
        if (!list || list.length === 0) {
            container.innerHTML = '<span style="color:var(--text-dim);font-size:11px;letter-spacing:1px;">Aucun code généré</span>';
            return;
        }
        container.innerHTML = list.map(c => `
            <div style="display:flex;align-items:center;justify-content:space-between;padding:10px 14px;
                        background:rgba(201,168,76,0.05);border:1px solid var(--border-gold);border-radius:1px;
                        opacity:${c.is_used ? '0.5' : '1'};">
                <div style="display:flex;flex-direction:column;gap:3px;">
                    <span style="font-family:'Cormorant Garamond',serif;font-size:16px;font-weight:700;
                                 letter-spacing:3px;color:var(--gold-light);">${c.code}</span>
                    <span style="font-size:10px;color:var(--gold);letter-spacing:1px;">
                        ${VIP_LABELS[c.vip_level] || c.vip_level} — ${c.duration_days ? c.duration_days + ' jours' : '♾ Permanent'}
                    </span>
                    <span style="font-size:10px;color:${c.is_used ? 'rgba(192,57,43,0.9)' : '#27ae60'};">
                        ${c.is_used ? '✗ Utilisé par ' + (c.used_by || '?') : '✓ Disponible'}
                    </span>
                </div>
                ${!c.is_used ? `
                <button class="admin-cancel-btn vip-del-btn" data-codeid="${c.id}"
                    style="font-size:9px;padding:6px 12px;border-color:rgba(192,57,43,0.4);color:rgba(192,57,43,0.9);">
                    Supprimer
                </button>` : ''}
            </div>
        `).join('');
        container.querySelectorAll('.vip-del-btn').forEach(btn => {
            btn.addEventListener('click', function() {
                this.disabled = true;
                this.textContent = '...';
                fetch(`https://${GetParentResourceName()}/adminDeleteVipCode`, {
                    method: 'POST', headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ codeId: parseInt(this.dataset.codeid) })
                }).then(r => r.json()).then(data => {
                    if (data.success) this.closest('div[style]').remove();
                    else { this.disabled = false; this.textContent = 'Supprimer'; }
                });
            });
        });
    });
}

// ── Réception de la mise à jour de statut VIP depuis le serveur ──
window.addEventListener('message', function(event) {
    if (event.data.type === 'vipStatusUpdate') {
        console.log('[VIP] Statut mis à jour:', event.data);
    }
});


(function initTheme() {
    const saved = localStorage.getItem('boutique-theme');
    if (saved === 'dark') {
        document.documentElement.classList.add('theme-dark');
    }
    updateThemeToggleUI();
})();

function updateThemeToggleUI() {
    const isDark = document.documentElement.classList.contains('theme-dark');
    const icon   = document.getElementById('themeIcon');
    if (!icon) return;
    icon.className = isDark ? 'fas fa-sun' : 'fas fa-moon';
}

document.addEventListener('DOMContentLoaded', function() {
    const toggle = document.getElementById('themeToggle');
    if (toggle) {
        toggle.addEventListener('click', function() {
            const isDark = document.documentElement.classList.toggle('theme-dark');
            localStorage.setItem('boutique-theme', isDark ? 'dark' : 'light');
            updateThemeToggleUI();
        });
    }
});

function showPackPreview(pack) {
    const modal = document.querySelector('.pack-preview-modal');
    const title = modal.querySelector('.pack-title');
    const itemsContainer = modal.querySelector('.pack-items-scroll');
    const priceSpan = modal.querySelector('.pack-price span');
    const buyButton = modal.querySelector('.buy-pack-btn');
    title.textContent = pack.name;
    priceSpan.textContent = pack.price;
    itemsContainer.innerHTML = '';
    function createPackItem(item, type, quantity = null) {
        const div = document.createElement('div');
        div.className = 'pack-item';
        div.innerHTML = `
            <img src="${item.image}" alt="${item.name}">
            <div class="pack-item-type">${type}</div>
            <div class="pack-item-name">${item.name}</div>
            <div class="pack-item-quantity">Quantité : ${quantity || 1}</div>
        `;
        return div;
    }
    if (pack.content.vehicles) {
        pack.content.vehicles.forEach(vehicle => {
            itemsContainer.appendChild(createPackItem(vehicle, 'Véhicule', vehicle.count || 1));
        });
    }
    if (pack.content.weapons) {
        pack.content.weapons.forEach(weapon => {
            itemsContainer.appendChild(createPackItem(weapon, 'Arme', weapon.count || 1));
        });
    }
    if (pack.content.items) {
        pack.content.items.forEach(item => {
            itemsContainer.appendChild(createPackItem(item, 'Item', item.count || 1));
        });
    }
    buyButton.onclick = () => {
        fetch(`https://${GetParentResourceName()}/buyItem`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                itemName: pack.spawnName,
                category: 'packs',
                quantity: 1
            })
        });
        closePackPreview();
    };
    modal.style.display = 'flex';
}

function closePackPreview() {
    const modal = document.querySelector('.pack-preview-modal');
    modal.style.display = 'none';
}
document.querySelector('.close-preview-btn').addEventListener('click', closePackPreview);

// ══════════════════════════════════════════════════════════
// CASE OPENING — animation basée sur la transition CSS
// ══════════════════════════════════════════════════════════
function showCaseOpening(caseItem) {
    const modal        = document.querySelector('.case-opening-modal');
    const title        = modal.querySelector('.case-title');
    const wrapper      = modal.querySelector('.case-items-wrapper');
    const itemsScroll  = modal.querySelector('.case-items-scroll');
    const priceSpan    = modal.querySelector('.case-price span');
    const openButton   = modal.querySelector('.open-case-btn');

    title.textContent    = caseItem.name;
    priceSpan.textContent = caseItem.price;

    function createCaseItem(item, isWinner = false) {
        const div = document.createElement('div');
        div.className = 'case-item' + (isWinner ? ' winning-item' : '');
        div.innerHTML = `
            <img src="${item.image}" alt="${item.name}">
            <div class="case-item-name">${item.name}</div>
            <div class="case-item-rarity ${item.rarity}">${item.rarity}</div>
        `;
        return div;
    }

    function notify(msg) {
        fetch(`https://${GetParentResourceName()}/showNotification`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ message: msg })
        });
    }

    function disableTransition() {
        itemsScroll.style.transition = 'none';
    }
    function enableTransition() {
        void itemsScroll.offsetHeight;
        itemsScroll.style.transition = '';
    }

    const TOTAL       = 50;
    const WINNER_IDX  = 35;
    const GAP         = 8;

    function getItemWidth() {
        const first = itemsScroll.children[0];
        return first ? first.offsetWidth + GAP : 158;
    }

    function calcFinalPosition(itemW) {
        const wrapperW = wrapper.offsetWidth;
        const center   = wrapperW / 2;
        return -(WINNER_IDX * itemW) + center - itemW / 2;
    }

    function fillScroll(sequence) {
        itemsScroll.innerHTML = '';
        sequence.forEach((item, idx) => {
            itemsScroll.appendChild(createCaseItem(item, idx === WINNER_IDX));
        });
    }

    function buildRandomSequence(winningItem) {
        const pool = caseItem.possible_items;
        const seq  = [];
        for (let i = 0; i < TOTAL; i++) {
            if (i === WINNER_IDX) {
                seq.push(winningItem);
            } else {
                let pick;
                do {
                    pick = pool[Math.floor(Math.random() * pool.length)];
                } while (Math.abs(i - WINNER_IDX) < 3 && pick.name === winningItem.name);
                seq.push(pick);
            }
        }
        return seq;
    }

    const previewSeq = [];
    for (let i = 0; i < TOTAL; i++) {
        previewSeq.push(caseItem.possible_items[Math.floor(Math.random() * caseItem.possible_items.length)]);
    }
    fillScroll(previewSeq);

    modal.style.display = 'flex';

    disableTransition();
    itemsScroll.style.transform = 'translateX(0px)';
    void itemsScroll.offsetHeight;

    openButton.disabled = false;

    openButton.addEventListener('click', function handler() {
        openButton.removeEventListener('click', handler);

        if (currentCredits < caseItem.price) {
            notify('~r~Vous n\'avez pas assez de crédits');
            openButton.addEventListener('click', handler);
            return;
        }

        openButton.disabled = true;

        fetch(`https://${GetParentResourceName()}/getBoxWinningItem`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ caseId: caseItem.spawnName })
        })
        .then(r => r.json())
        .then(data => {
            if (!data.success) {
                notify('~r~Erreur lors de la détermination du prix');
                openButton.disabled = false;
                openButton.addEventListener('click', handler);
                return;
            }

            const winningItem = data.winningItem;

            fetch(`https://${GetParentResourceName()}/buyItem`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    itemName: caseItem.spawnName,
                    category: 'caisses',
                    quantity: 1,
                    isOpeningCase: true
                })
            })
            .then(r => r.json())
            .then(buyData => {
                if (!buyData.success) {
                    notify(`~r~${buyData.message || 'Échec de l\'achat'}`);
                    openButton.disabled = false;
                    openButton.addEventListener('click', handler);
                    return;
                }

                const sequence = buildRandomSequence(winningItem);

                disableTransition();
                fillScroll(sequence);
                itemsScroll.style.transform = 'translateX(0px)';
                void itemsScroll.offsetHeight;

                const itemW    = getItemWidth();
                const finalPos = calcFinalPosition(itemW);

                enableTransition();
                itemsScroll.style.transform = `translateX(${finalPos}px)`;

                itemsScroll.addEventListener('transitionend', function onEnd() {
                    itemsScroll.removeEventListener('transitionend', onEnd);

                    const winEl = itemsScroll.children[WINNER_IDX];
                    if (winEl) winEl.classList.add('highlighted');

                    notify(`~g~Vous avez gagné : ${winningItem.name}`);

                    fetch(`https://${GetParentResourceName()}/casePrizeWon`, {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({
                            caseId: caseItem.spawnName,
                            prizeItem: winningItem
                        })
                    });

                    setTimeout(() => {
                        openButton.disabled = false;
                        openButton.addEventListener('click', handler);
                    }, 2000);
                }, { once: true });
            });
        })
        .catch(err => {
            console.error('Erreur caisse:', err);
            notify('~r~Erreur de communication avec le serveur');
            openButton.disabled = false;
            openButton.addEventListener('click', handler);
        });
    });
}

function closeCaseOpening() {
    const modal       = document.querySelector('.case-opening-modal');
    const itemsScroll = modal.querySelector('.case-items-scroll');
    itemsScroll.style.transition = 'none';
    itemsScroll.style.transform  = 'translateX(0px)';
    modal.style.display = 'none';
}

document.querySelector('.close-case-btn').addEventListener('click', closeCaseOpening);

function showCasePreview(caseItem) {
    const modal          = document.querySelector('.case-preview-modal');
    const title          = modal.querySelector('.case-preview-title');
    const itemsContainer = modal.querySelector('.case-preview-items');
    const priceSpan      = modal.querySelector('.case-price span');
    const openButton     = modal.querySelector('.start-case-opening-btn');

    title.textContent     = `${caseItem.name} - Contenu possible`;
    priceSpan.textContent = caseItem.price;
    itemsContainer.innerHTML = '';

    function createPreviewItem(item) {
        const div = document.createElement('div');
        div.className = 'case-preview-item';
        
        let typeLabel = '';
        let extraInfo = '';
        
        switch(item.type) {
            case 'vehicle':  typeLabel = 'Véhicule'; break;
            case 'weapon':   typeLabel = 'Arme';     break;
            case 'money':
                typeLabel = 'Argent';
                extraInfo = `${item.amount.toLocaleString()} $`;
                break;
            case 'item':
                typeLabel = 'Item';
                if (item.count > 1) extraInfo = `Quantité : ${item.count}`;
                break;
        }
        
        div.innerHTML = `
            <img src="${item.image}" alt="${item.name}">
            <div class="case-preview-item-name">${item.name}</div>
            <div class="case-preview-item-type">${typeLabel}${extraInfo ? ` - ${extraInfo}` : ''}</div>
            <div class="case-preview-item-rarity ${item.rarity}">${item.rarity}</div>
        `;
        return div;
    }

    const rarityOrder = { legendary: 0, epic: 1, rare: 2, uncommon: 3, common: 4 };
    const sortedItems = [...caseItem.possible_items].sort((a, b) =>
        rarityOrder[a.rarity] - rarityOrder[b.rarity]
    );
    sortedItems.forEach(item => itemsContainer.appendChild(createPreviewItem(item)));

    openButton.onclick = () => {
        closeCasePreview();
        showCaseOpening(caseItem);
    };
    modal.style.display = 'flex';
}

function closeCasePreview() {
    document.querySelector('.case-preview-modal').style.display = 'none';
}
document.querySelector('.close-case-preview-btn').addEventListener('click', closeCasePreview);

function createInventoryCard(item) {
    const card = document.createElement('div');
    card.className = 'item-card inventory-card';
    const purchaseDate = new Date(item.purchase_date);
    const formattedDate = purchaseDate.toLocaleDateString('fr-FR', {
        day: '2-digit', month: '2-digit', year: 'numeric',
        hour: '2-digit', minute: '2-digit'
    });
    let categoryIcon = 'fa-box';
    if (item.category === 'vehicules') categoryIcon = 'fa-car';
    else if (item.category === 'armes') categoryIcon = 'fa-gun';
    else if (item.category === 'consommables') categoryIcon = 'fa-shopping-cart';
    
    card.innerHTML = `
        <div class="vehicle-image">
            <img src="${findItemImage(item.item_name)}" alt="${item.item_label}">
            <div class="vehicle-tags">
                <span class="tag tag-${item.category}">${item.category}</span>
            </div>
        </div>
        <div class="vehicle-info">
            <div class="vehicle-name">${item.item_label}</div>
            <div class="vehicle-quantity">Quantité: ${item.quantity}</div>
            <div class="vehicle-date">Acheté le: ${formattedDate}</div>
            <div class="vehicle-controls inventory-controls">
                <div class="price">
                    <i class="fas fa-gem"></i>
                    <span>${item.price}</span>
                </div>
                <div class="inventory-buttons">
                    <button class="claim-btn" data-id="${item.id}">Réclamer</button>
                    <button class="refund-btn" data-id="${item.id}">Rembourser</button>
                </div>
            </div>
        </div>
    `;
    card.querySelector('.claim-btn').addEventListener('click', function() {
        fetch(`https://${GetParentResourceName()}/claimItem`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ itemId: parseInt(this.dataset.id) })
        }).then(r => r.json()).then(data => { if (data.success) loadPendingItems(); });
    });
    card.querySelector('.refund-btn').addEventListener('click', function() {
        fetch(`https://${GetParentResourceName()}/refundItem`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ itemId: parseInt(this.dataset.id) })
        }).then(r => r.json()).then(data => { if (data.success) loadPendingItems(); });
    });
    
    return card;
}

function loadPendingItems() {
    fetch(`https://${GetParentResourceName()}/getPendingItems`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    }).then(r => r.json())
    .then(items => {
        const grid = document.querySelector('.vehicles-grid');
        grid.innerHTML = '';
        
        if (items.length === 0) {
            const emptyMessage = document.createElement('div');
            emptyMessage.className = 'empty-inventory';
            emptyMessage.innerHTML = `
                <i class="fas fa-inbox"></i>
                <span>Inventaire vide</span>
            `;
            grid.appendChild(emptyMessage);
        } else {
            items.forEach(item => grid.appendChild(createInventoryCard(item)));
        }
        const inventoryTab = document.querySelector('.tab[data-tab="inventory"]');
        if (inventoryTab) inventoryTab.textContent = `Inventaire (${items.length})`;
    });
}

function showAdminModal(action) {
    if (!document.querySelector('.admin-modal')) {
        const modal = document.createElement('div');
        modal.className = 'admin-modal';
        modal.innerHTML = `
            <div class="admin-modal-content">
                <div class="admin-modal-header">
                    <h2 class="admin-modal-title"></h2>
                    <button class="close-admin-modal">×</button>
                </div>
                <div class="admin-modal-body">
                    <div class="admin-input-group">
                        <label>ID du joueur</label>
                        <input type="number" id="admin-player-id" placeholder="Entrez l'ID du joueur" min="1">
                    </div>
                    <div class="admin-input-group">
                        <label>Montant</label>
                        <input type="number" id="admin-amount" placeholder="Entrez le montant" min="1">
                    </div>
                </div>
                <div class="admin-modal-footer">
                    <button class="admin-cancel-btn">Annuler</button>
                    <button class="admin-confirm-btn"></button>
                </div>
            </div>
        `;
        document.body.appendChild(modal);
        modal.querySelector('.close-admin-modal').addEventListener('click', closeAdminModal);
        modal.querySelector('.admin-cancel-btn').addEventListener('click', closeAdminModal);
    }
    const modal      = document.querySelector('.admin-modal');
    const title      = modal.querySelector('.admin-modal-title');
    const confirmBtn = modal.querySelector('.admin-confirm-btn');
    
    if (action === 'add') {
        title.textContent       = 'Ajouter des coins';
        confirmBtn.textContent  = 'Ajouter';
        confirmBtn.dataset.action = 'add';
    } else if (action === 'remove') {
        title.textContent       = 'Retirer des coins';
        confirmBtn.textContent  = 'Retirer';
        confirmBtn.dataset.action = 'remove';
    }

    confirmBtn.onclick = function() {
        const playerId = document.getElementById('admin-player-id').value;
        const amount   = document.getElementById('admin-amount').value;
        
        if (!playerId || !amount) {
            fetch(`https://${GetParentResourceName()}/showNotification`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ message: '~r~Veuillez remplir tous les champs' })
            });
            return;
        }
        const endpoint = action === 'add' ? 'adminAddCredits' : 'adminRemoveCredits';
        fetch(`https://${GetParentResourceName()}/${endpoint}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ targetId: parseInt(playerId), amount: parseInt(amount) })
        }).then(r => r.json())
        .then(data => {
            const color = data.success ? '~g~' : '~r~';
            fetch(`https://${GetParentResourceName()}/showNotification`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ message: `${color}${data.message}` })
            });
            if (data.success) closeAdminModal();
        })
        .catch(() => {
            fetch(`https://${GetParentResourceName()}/showNotification`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ message: '~r~Erreur lors de la communication avec le serveur' })
            });
        });
    };

    modal.style.display = 'flex';
}

function closeAdminModal() {
    const modal = document.querySelector('.admin-modal');
    if (modal) {
        document.getElementById('admin-player-id').value = '';
        document.getElementById('admin-amount').value    = '';
        modal.style.display = 'none';
    }
}