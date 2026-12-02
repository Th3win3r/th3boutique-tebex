CREATE TABLE IF NOT EXISTS player_boutique (
    identifier VARCHAR(50) PRIMARY KEY,
    credits INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS purchase_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    identifier VARCHAR(50) NOT NULL,
    item_name VARCHAR(50) NOT NULL,
    item_label VARCHAR(50) NOT NULL,
    price INT NOT NULL,
    purchase_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS pending_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    identifier VARCHAR(50) NOT NULL,
    category VARCHAR(50) NOT NULL,
    item_name VARCHAR(50) NOT NULL,
    item_label VARCHAR(50) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price INT NOT NULL,
    purchase_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS boutique_admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    identifier VARCHAR(50) NOT NULL UNIQUE,
    added_by VARCHAR(50) NOT NULL,
    added_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des VIP actifs
CREATE TABLE IF NOT EXISTS player_vip (
    id INT AUTO_INCREMENT PRIMARY KEY,
    identifier VARCHAR(50) NOT NULL UNIQUE,
    vip_level VARCHAR(50) NOT NULL,
    expires_at TIMESTAMP NULL DEFAULT NULL,  -- NULL = permanent
    granted_by VARCHAR(50) NOT NULL,
    granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des codes VIP générés par les admins
CREATE TABLE IF NOT EXISTS vip_codes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    vip_level VARCHAR(50) NOT NULL,
    duration_days INT NULL DEFAULT NULL,     -- NULL = permanent
    created_by VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    used_by VARCHAR(50) NULL DEFAULT NULL,
    used_at TIMESTAMP NULL DEFAULT NULL,
    is_used TINYINT(1) NOT NULL DEFAULT 0
);
