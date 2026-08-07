#!/bin/bash

# Trade.io Termux Installer
# Full-featured trading platform with deposit/withdrawal

set -e

echo "=================================================="
echo "  Trade.io - Termux Installer"
echo "=================================================="

echo "[1/4] Updating packages and installing Python..."
pkg update -y && pkg upgrade -y
pkg install python -y

echo "[2/4] Creating ~/trade.io directory..."
mkdir -p ~/Trade.io
cd ~/Trade.io

echo "[3/4] Writing index.html..."
cat > index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Trade.io - Trading Platform</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet" />
    <style>
        /* ===== ROOT ===== */
        :root {
            --bg-primary: #0b0e1a;
            --bg-secondary: #13182b;
            --bg-card: #1a2140;
            --bg-card-hover: #232b52;
            --border-color: #2a3466;
            --text-primary: #f0f4ff;
            --text-secondary: #8892b0;
            --text-muted: #5a6a9a;
            --accent-green: #00d4aa;
            --accent-red: #ff4466;
            --accent-blue: #4a7aff;
            --accent-purple: #7c5cfc;
            --accent-gold: #ffb347;
            --shadow: 0 8px 32px rgba(0,0,0,0.6);
            --radius: 14px;
            --transition: all 0.3s ease;
        }
        * { margin:0; padding:0; box-sizing:border-box; }
        body {
            font-family: 'Inter', sans-serif;
            background: var(--bg-primary);
            color: var(--text-primary);
            min-height: 100vh;
            overflow-x: hidden;
        }
        ::-webkit-scrollbar { width:6px; height:6px; }
        ::-webkit-scrollbar-track { background:var(--bg-secondary); }
        ::-webkit-scrollbar-thumb { background:var(--border-color); border-radius:10px; }
        ::-webkit-scrollbar-thumb:hover { background:var(--accent-blue); }

        .app-container {
            display: flex;
            flex-direction: column;
            max-width: 1440px;
            margin: 0 auto;
            padding: 0 20px 20px;
            min-height: 100vh;
        }

        /* ===== HEADER ===== */
        .header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 16px 0;
            border-bottom: 1px solid var(--border-color);
            flex-wrap: wrap;
            gap: 12px;
        }
        .logo {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 24px;
            font-weight: 800;
            background: linear-gradient(135deg, var(--accent-blue), var(--accent-purple));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            letter-spacing: -0.5px;
        }
        .logo i { font-size:28px; background:linear-gradient(135deg, var(--accent-blue), var(--accent-purple)); -webkit-background-clip:text; -webkit-text-fill-color:transparent; }
        .logo span { font-weight:300; -webkit-text-fill-color:var(--text-secondary); }

        .header-controls {
            display: flex;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
        }
        .balance-display {
            background: var(--bg-card);
            padding: 8px 18px;
            border-radius: 30px;
            font-weight: 600;
            font-size: 14px;
            border: 1px solid var(--border-color);
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .balance-display i { color: var(--accent-gold); }
        .balance-display .amount { color: var(--accent-green); }
        .user-avatar {
            width: 40px; height:40px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--accent-blue), var(--accent-purple));
            display: flex; align-items: center; justify-content: center;
            font-weight: 700; font-size:16px;
            cursor: pointer;
            border:2px solid transparent;
            transition: var(--transition);
        }
        .user-avatar:hover { border-color:var(--accent-green); transform:scale(1.05); }

        /* ===== TABS ===== */
        .tab-nav {
            display: flex;
            gap: 6px;
            margin: 12px 0 0;
            border-bottom: 1px solid var(--border-color);
            flex-wrap: wrap;
        }
        .tab-nav button {
            background: transparent;
            border: none;
            color: var(--text-secondary);
            padding: 10px 20px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            border-bottom: 3px solid transparent;
            transition: var(--transition);
            font-family: 'Inter', sans-serif;
        }
        .tab-nav button:hover { color: var(--text-primary); }
        .tab-nav button.active {
            color: var(--accent-blue);
            border-bottom-color: var(--accent-blue);
        }

        .tab-content {
            display: none;
            margin-top: 20px;
        }
        .tab-content.active { display: block; }

        /* ===== DASHBOARD ===== */
        .main-grid {
            display: grid;
            grid-template-columns: 1fr 340px;
            gap: 20px;
        }
        .left-col { display: flex; flex-direction: column; gap:20px; }
        .chart-wrapper {
            background: var(--bg-card);
            border-radius: var(--radius);
            padding: 20px;
            border: 1px solid var(--border-color);
        }
        .chart-header {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom:16px; flex-wrap:wrap; gap:10px;
        }
        .chart-title {
            display: flex; align-items: center; gap:12px;
        }
        .chart-title h3 { font-weight:600; font-size:18px; }
        .chart-title .asset-select {
            background: var(--bg-secondary); border:1px solid var(--border-color);
            color: var(--text-primary); padding:6px 14px; border-radius:8px;
            font-size:13px; cursor:pointer; outline:none; font-family:inherit;
        }
        .chart-title .asset-select option { background:var(--bg-secondary); }
        .chart-timeframes {
            display: flex; gap:6px;
        }
        .chart-timeframes button {
            background:transparent; border:1px solid var(--border-color);
            color:var(--text-secondary); padding:4px 12px; border-radius:6px;
            font-size:11px; font-weight:500; cursor:pointer; transition:var(--transition);
            font-family:inherit;
        }
        .chart-timeframes button:hover,
        .chart-timeframes button.active {
            background:var(--accent-blue); color:#fff; border-color:var(--accent-blue);
        }
        .chart-container { position:relative; height:340px; }

        .trading-controls {
            display: grid; grid-template-columns:1fr 1fr; gap:12px; margin-top:16px;
        }
        .trade-control-group {
            display: flex; flex-direction: column; gap:4px;
        }
        .trade-control-group label {
            font-size:11px; color:var(--text-secondary); text-transform:uppercase; letter-spacing:0.5px;
        }
        .trade-control-group input,
        .trade-control-group select {
            background:var(--bg-secondary); border:1px solid var(--border-color);
            color:var(--text-primary); padding:8px 12px; border-radius:8px;
            font-size:14px; font-family:inherit; outline:none; width:100%;
        }
        .trade-control-group input:focus,
        .trade-control-group select:focus { border-color:var(--accent-blue); }
        .trade-buttons {
            display: grid; grid-template-columns:1fr 1fr; gap:10px; margin-top:8px; grid-column:1/-1;
        }
        .btn-trade {
            padding:14px; border:none; border-radius:10px; font-weight:700; font-size:16px;
            cursor:pointer; transition:var(--transition); font-family:inherit;
            text-transform:uppercase; letter-spacing:0.5px;
        }
        .btn-trade.call {
            background:linear-gradient(135deg, var(--accent-green), #00b894); color:#fff;
        }
        .btn-trade.call:hover { transform:translateY(-2px); box-shadow:0 8px 24px rgba(0,212,170,0.3); }
        .btn-trade.put {
            background:linear-gradient(135deg, var(--accent-red), #e0316b); color:#fff;
        }
        .btn-trade.put:hover { transform:translateY(-2px); box-shadow:0 8px 24px rgba(255,68,102,0.3); }
        .btn-trade:disabled { opacity:0.5; cursor:not-allowed; transform:none !important; }
        .trade-result {
            grid-column:1/-1; text-align:center; padding:8px; border-radius:8px;
            font-weight:600; font-size:14px; min-height:40px;
            display:flex; align-items:center; justify-content:center;
        }
        .trade-result.win { background:rgba(0,212,170,0.15); color:var(--accent-green); }
        .trade-result.loss { background:rgba(255,68,102,0.15); color:var(--accent-red); }
        .trade-result.pending { background:rgba(74,122,255,0.15); color:var(--accent-blue); }

        .card {
            background: var(--bg-card);
            border-radius: var(--radius);
            padding: 18px 20px;
            border: 1px solid var(--border-color);
        }
        .card-title {
            font-size:14px; font-weight:600; margin-bottom:14px;
            display:flex; align-items:center; gap:8px; color:var(--text-secondary);
        }
        .card-title i { color:var(--accent-blue); }

        .indicator-grid {
            display:grid; grid-template-columns:1fr 1fr; gap:8px;
        }
        .indicator-item {
            background:var(--bg-secondary); padding:10px 12px; border-radius:8px;
            text-align:center; border:1px solid transparent; transition:var(--transition); cursor:pointer;
        }
        .indicator-item:hover { border-color:var(--accent-blue); }
        .indicator-item .label { font-size:10px; color:var(--text-muted); text-transform:uppercase; letter-spacing:0.3px; }
        .indicator-item .value { font-size:18px; font-weight:700; margin-top:2px; }
        .indicator-item .value.bullish { color:var(--accent-green); }
        .indicator-item .value.bearish { color:var(--accent-red); }
        .indicator-item .value.neutral { color:var(--accent-gold); }

        .right-col { display:flex; flex-direction:column; gap:20px; }

        /* ===== BOT CARD ===== */
        .bot-status {
            display:flex; align-items:center; gap:12px; padding:10px 14px;
            background:var(--bg-secondary); border-radius:10px; margin-bottom:12px;
        }
        .bot-status .status-dot {
            width:10px; height:10px; border-radius:50%; background:var(--accent-red);
            transition:var(--transition);
        }
        .bot-status .status-dot.active { background:var(--accent-green); box-shadow:0 0 12px rgba(0,212,170,0.4); }
        .bot-status .bot-name { font-weight:600; font-size:14px; }
        .bot-status .bot-detail { font-size:12px; color:var(--text-secondary); margin-left:auto; }
        .bot-controls {
            display:flex; gap:8px; flex-wrap:wrap;
        }
        .bot-controls button {
            padding:6px 16px; border:none; border-radius:6px; font-weight:600; font-size:12px;
            cursor:pointer; transition:var(--transition); font-family:inherit;
            background:var(--bg-secondary); color:var(--text-primary); border:1px solid var(--border-color);
        }
        .bot-controls button:hover { border-color:var(--accent-blue); }
        .bot-controls button.primary { background:var(--accent-blue); color:#fff; border-color:var(--accent-blue); }
        .bot-controls button.primary:hover { background:#3a6ae0; }
        .bot-controls button.danger { border-color:var(--accent-red); color:var(--accent-red); }
        .bot-controls button.danger:hover { background:var(--accent-red); color:#fff; }

        .strategy-item {
            display:flex; justify-content:space-between; align-items:center;
            padding:8px 0; border-bottom:1px solid var(--border-color); font-size:13px;
        }
        .strategy-item:last-child { border-bottom:none; }
        .strategy-item .name { font-weight:500; }
        .strategy-item .badge {
            font-size:10px; padding:2px 10px; border-radius:20px; font-weight:600;
        }
        .strategy-item .badge.active { background:rgba(0,212,170,0.2); color:var(--accent-green); }
        .strategy-item .badge.inactive { background:rgba(255,68,102,0.15); color:var(--accent-red); }
        .strategy-item .badge.testing { background:rgba(255,179,71,0.2); color:var(--accent-gold); }

        .strategy-add {
            display:flex; gap:8px; margin-top:10px;
        }
        .strategy-add input {
            flex:1; background:var(--bg-secondary); border:1px solid var(--border-color);
            color:var(--text-primary); padding:8px 12px; border-radius:8px;
            font-size:13px; font-family:inherit; outline:none;
        }
        .strategy-add input:focus { border-color:var(--accent-blue); }
        .strategy-add button {
            padding:8px 16px; background:var(--accent-blue); border:none; border-radius:8px;
            color:#fff; font-weight:600; cursor:pointer; transition:var(--transition); font-family:inherit;
        }
        .strategy-add button:hover { background:#3a6ae0; }

        /* ===== PAYMENTS PORTAL ===== */
        .payment-methods {
            display:flex; flex-wrap:wrap; gap:8px; margin-bottom:12px;
        }
        .payment-method {
            padding:8px 14px; background:var(--bg-secondary); border:1px solid var(--border-color);
            border-radius:8px; font-size:12px; font-weight:500; cursor:pointer;
            transition:var(--transition); display:flex; align-items:center; gap:6px;
            color:var(--text-secondary);
        }
        .payment-method:hover,
        .payment-method.active { border-color:var(--accent-blue); color:var(--text-primary); background:var(--bg-card-hover); }
        .payment-method i { font-size:16px; }
        .payment-amount {
            display:flex; gap:8px; align-items:center; margin-top:8px; flex-wrap:wrap;
        }
        .payment-amount input {
            flex:1; min-width:100px;
            background:var(--bg-secondary); border:1px solid var(--border-color);
            color:var(--text-primary); padding:10px 14px; border-radius:8px;
            font-size:14px; font-family:inherit; outline:none;
        }
        .payment-amount input:focus { border-color:var(--accent-blue); }
        .payment-amount button {
            padding:10px 24px; background:linear-gradient(135deg, var(--accent-green), #00b894);
            border:none; border-radius:8px; color:#fff; font-weight:700; cursor:pointer;
            transition:var(--transition); font-family:inherit; font-size:14px;
        }
        .payment-amount button:hover { transform:scale(1.02); box-shadow:0 4px 20px rgba(0,212,170,0.3); }
        .payment-history {
            margin-top:12px; max-height:80px; overflow-y:auto; font-size:12px;
        }
        .payment-history .entry {
            display:flex; justify-content:space-between; padding:4px 0;
            border-bottom:1px solid rgba(42,52,102,0.3); color:var(--text-secondary);
        }
        .payment-history .entry .amount { font-weight:600; }
        .payment-history .entry .amount.credit { color:var(--accent-green); }
        .payment-history .entry .amount.debit { color:var(--accent-red); }

        /* ===== PROFILE ===== */
        .profile-card {
            display: flex; gap: 30px; flex-wrap: wrap;
            background: var(--bg-card); border-radius: var(--radius); padding: 30px;
            border: 1px solid var(--border-color);
        }
        .profile-avatar {
            width: 120px; height: 120px; border-radius: 50%;
            background: linear-gradient(135deg, var(--accent-blue), var(--accent-purple));
            display: flex; align-items: center; justify-content: center;
            font-size: 48px; font-weight: 700; color: #fff;
        }
        .profile-info {
            flex: 1; min-width: 200px;
        }
        .profile-info .field {
            margin-bottom: 16px;
        }
        .profile-info .field label {
            display: block; font-size: 12px; color: var(--text-secondary); margin-bottom: 4px;
        }
        .profile-info .field input {
            width: 100%; max-width: 300px;
            background: var(--bg-secondary); border: 1px solid var(--border-color);
            color: var(--text-primary); padding: 8px 12px; border-radius: 8px;
            font-size: 14px; font-family: inherit; outline: none;
        }
        .profile-info .field input:focus { border-color: var(--accent-blue); }
        .profile-info .field .value {
            font-size: 16px; font-weight: 500;
        }

        /* ===== BOTS TAB ===== */
        .bots-grid {
            display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 20px;
        }
        .bot-card {
            background: var(--bg-card); border: 1px solid var(--border-color);
            border-radius: var(--radius); padding: 18px;
            transition: var(--transition);
        }
        .bot-card:hover { border-color: var(--accent-blue); }
        .bot-card .bot-header {
            display: flex; justify-content: space-between; align-items: center;
        }
        .bot-card .bot-header h4 { font-size: 16px; }
        .bot-card .bot-toggle {
            position: relative; width: 44px; height: 24px; background: var(--bg-secondary);
            border-radius: 12px; cursor: pointer; transition: var(--transition);
            border: 1px solid var(--border-color);
        }
        .bot-card .bot-toggle.active {
            background: var(--accent-green); border-color: var(--accent-green);
        }
        .bot-card .bot-toggle .slider {
            position: absolute; top: 2px; left: 2px;
            width: 18px; height: 18px; background: #fff; border-radius: 50%;
            transition: var(--transition);
        }
        .bot-card .bot-toggle.active .slider { left: 22px; }
        .bot-card .bot-settings {
            margin-top: 14px;
        }
        .bot-card .bot-settings .setting {
            display: flex; justify-content: space-between; margin-bottom: 8px;
            font-size: 13px;
        }
        .bot-card .bot-settings .setting input,
        .bot-card .bot-settings .setting select {
            background: var(--bg-secondary); border: 1px solid var(--border-color);
            color: var(--text-primary); padding: 4px 8px; border-radius: 6px;
            font-size: 12px; width: 100px; font-family: inherit;
        }
        .bot-card .bot-status-text {
            margin-top: 10px; font-size: 12px; color: var(--text-secondary);
        }

        /* ===== STRATEGIES TAB ===== */
        .strategies-grid {
            display: grid; grid-template-columns: repeat(auto-fill, minmax(250px, 1fr)); gap: 20px;
        }
        .strategy-card {
            background: var(--bg-card); border: 1px solid var(--border-color);
            border-radius: var(--radius); padding: 18px;
        }
        .strategy-card .strategy-header {
            display: flex; justify-content: space-between; align-items: center;
        }
        .strategy-card .strategy-header h4 { font-size: 15px; }
        .strategy-card .strategy-desc { font-size: 13px; color: var(--text-secondary); margin: 8px 0; }
        .strategy-card .strategy-params {
            font-size: 12px; color: var(--text-muted);
        }
        .strategy-card .strategy-params span { margin-right: 12px; }
        .strategy-card .strategy-actions {
            margin-top: 12px; display: flex; gap: 8px;
        }
        .strategy-card .strategy-actions button {
            padding: 4px 12px; border: 1px solid var(--border-color); background: var(--bg-secondary);
            border-radius: 6px; color: var(--text-primary); cursor: pointer; font-size: 12px;
            transition: var(--transition); font-family: inherit;
        }
        .strategy-card .strategy-actions button:hover { border-color: var(--accent-blue); }
        .strategy-card .strategy-actions button.active-btn { background: var(--accent-blue); color: #fff; border-color: var(--accent-blue); }
        .strategy-card .strategy-actions button.inactive-btn { border-color: var(--accent-red); color: var(--accent-red); }

        /* ===== WITHDRAWAL TAB ===== */
        .withdrawal-card {
            background: var(--bg-card); border-radius: var(--radius); padding: 24px;
            border: 1px solid var(--border-color);
        }
        .withdrawal-card .form-group {
            margin-bottom: 16px;
        }
        .withdrawal-card .form-group label {
            display: block; font-size: 13px; color: var(--text-secondary); margin-bottom: 4px;
        }
        .withdrawal-card .form-group input,
        .withdrawal-card .form-group select {
            width: 100%; max-width: 300px;
            background: var(--bg-secondary); border: 1px solid var(--border-color);
            color: var(--text-primary); padding: 8px 12px; border-radius: 8px;
            font-size: 14px; font-family: inherit; outline: none;
        }
        .withdrawal-card .form-group input:focus,
        .withdrawal-card .form-group select:focus { border-color: var(--accent-blue); }
        .withdrawal-card button {
            padding: 10px 30px; background: var(--accent-red); border: none;
            border-radius: 8px; color: #fff; font-weight: 700; cursor: pointer;
            transition: var(--transition); font-family: inherit;
        }
        .withdrawal-card button:hover { opacity: 0.8; transform: scale(1.02); }
        .withdrawal-history {
            margin-top: 24px;
        }
        .withdrawal-history table {
            width: 100%; border-collapse: collapse; font-size: 13px;
        }
        .withdrawal-history th {
            text-align: left; padding: 8px 0; border-bottom: 1px solid var(--border-color);
            color: var(--text-secondary);
        }
        .withdrawal-history td {
            padding: 8px 0; border-bottom: 1px solid rgba(42,52,102,0.3);
        }
        .withdrawal-history .status.pending { color: var(--accent-gold); }
        .withdrawal-history .status.completed { color: var(--accent-green); }
        .withdrawal-history .status.failed { color: var(--accent-red); }

        /* ===== NOTIFICATION ===== */
        .notification {
            position: fixed; bottom: 30px; right: 30px;
            background: var(--bg-card); border: 1px solid var(--border-color);
            padding: 16px 24px; border-radius: var(--radius); box-shadow: var(--shadow);
            max-width: 360px; z-index: 999;
            transform: translateX(120%);
            transition: transform 0.4s cubic-bezier(0.22,1,0.36,1);
            border-left: 4px solid var(--accent-blue);
        }
        .notification.show { transform: translateX(0); }
        .notification .title { font-weight:600; font-size:14px; }
        .notification .desc { font-size:13px; color:var(--text-secondary); margin-top:4px; }
        .notification .close-btn {
            position:absolute; top:8px; right:12px;
            background:none; border:none; color:var(--text-muted); cursor:pointer; font-size:16px;
        }

        /* ===== RESPONSIVE ===== */
        @media (max-width:1024px) {
            .main-grid { grid-template-columns:1fr; }
            .right-col { display:grid; grid-template-columns:1fr 1fr; gap:20px; }
        }
        @media (max-width:720px) {
            .right-col { grid-template-columns:1fr; }
            .header { flex-direction:column; align-items:stretch; }
            .header-controls { justify-content:space-between; }
            .trading-controls { grid-template-columns:1fr; }
            .trade-buttons { grid-template-columns:1fr 1fr; }
            .chart-container { height:220px; }
            .payment-methods { justify-content:center; }
            .profile-card { flex-direction:column; align-items:center; }
            .bots-grid { grid-template-columns:1fr; }
            .strategies-grid { grid-template-columns:1fr; }
        }
        @media (max-width:480px) {
            .app-container { padding:0 10px 10px; }
            .tab-nav button { padding:8px 12px; font-size:12px; }
        }

        .live-dot {
            display:inline-block; width:8px; height:8px;
            background:var(--accent-green); border-radius:50%;
            animation:pulse-dot 1.5s ease-in-out infinite;
            margin-right:6px;
        }
        @keyframes pulse-dot {
            0%,100% { opacity:1; } 50% { opacity:0.3; }
        }
        .text-green { color:var(--accent-green); }
        .text-red { color:var(--accent-red); }
        .text-gold { color:var(--accent-gold); }
        .text-blue { color:var(--accent-blue); }
        .mt-8 { margin-top:8px; }
        .flex-between { display:flex; justify-content:space-between; align-items:center; }
        .tab-pane { display: none; }
        .tab-pane.active { display: block; }
    </style>
</head>
<body>
<div class="app-container">

    <!-- ===== HEADER ===== -->
    <header class="header">
        <div class="logo"><i class="fas fa-chart-line"></i> Trade<span>.io</span></div>
        <div class="header-controls">
            <div class="balance-display"><i class="fas fa-wallet"></i> Balance: <span class="amount" id="balanceDisplay">$10,000.00</span></div>
            <div class="balance-display" style="border-color:var(--accent-green);">
                <i class="fas fa-coins"></i> Profit: <span class="amount" id="profitDisplay" style="color:var(--accent-green);">+$0.00</span>
            </div>
            <div class="user-avatar" id="avatarDisplay">JD</div>
        </div>
    </header>

    <!-- ===== TABS ===== -->
    <nav class="tab-nav">
        <button class="active" data-tab="dashboard"><i class="fas fa-home"></i> Dashboard</button>
        <button data-tab="profile"><i class="fas fa-user"></i> Profile</button>
        <button data-tab="bots"><i class="fas fa-robot"></i> Bots</button>
        <button data-tab="strategies"><i class="fas fa-layer-group"></i> Strategies</button>
        <button data-tab="withdrawals"><i class="fas fa-credit-card"></i> Withdrawals</button>
    </nav>

    <!-- ===== TAB: DASHBOARD ===== -->
    <div class="tab-content active" id="tab-dashboard">
        <div class="ticker-bar" id="tickerBar"></div>
        <div class="main-grid">
            <div class="left-col">
                <div class="chart-wrapper">
                    <div class="chart-header">
                        <div class="chart-title">
                            <h3><span class="live-dot"></span> <span id="chartAssetLabel">BTC/USD</span></h3>
                            <select class="asset-select" id="assetSelect">
                                <option value="BTC">BTC/USD</option>
                                <option value="ETH">ETH/USD</option>
                                <option value="EUR">EUR/USD</option>
                                <option value="GBP">GBP/USD</option>
                                <option value="XAU">XAU/USD</option>
                                <option value="SOL">SOL/USD</option>
                            </select>
                        </div>
                        <div class="chart-timeframes">
                            <button data-tf="1m">1m</button>
                            <button data-tf="5m" class="active">5m</button>
                            <button data-tf="15m">15m</button>
                            <button data-tf="1h">1h</button>
                        </div>
                    </div>
                    <div class="chart-container"><canvas id="mainChart"></canvas></div>
                    <div class="trading-controls">
                        <div class="trade-control-group">
                            <label>Amount ($)</label>
                            <input type="number" id="tradeAmount" value="100" min="1" step="1" />
                        </div>
                        <div class="trade-control-group">
                            <label>Duration</label>
                            <select id="tradeDuration">
                                <option value="60">1 min</option>
                                <option value="120">2 min</option>
                                <option value="300" selected>5 min</option>
                                <option value="600">10 min</option>
                                <option value="900">15 min</option>
                            </select>
                        </div>
                        <div class="trade-buttons">
                            <button class="btn-trade call" id="btnCall">⬆ Call</button>
                            <button class="btn-trade put" id="btnPut">⬇ Put</button>
                        </div>
                        <div class="trade-result" id="tradeResult">Ready to trade</div>
                    </div>
                </div>
                <div class="card">
                    <div class="card-title"><i class="fas fa-chart-bar"></i> Analysis Tools</div>
                    <div class="indicator-grid" id="indicatorGrid">
                        <div class="indicator-item"><div class="label">RSI (14)</div><div class="value neutral" id="rsiValue">--</div></div>
                        <div class="indicator-item"><div class="label">MACD</div><div class="value neutral" id="macdValue">--</div></div>
                        <div class="indicator-item"><div class="label">SMA (20)</div><div class="value neutral" id="smaValue">--</div></div>
                        <div class="indicator-item"><div class="label">Volatility</div><div class="value neutral" id="volatilityValue">--</div></div>
                    </div>
                </div>
            </div>
            <div class="right-col">
                <div class="card">
                    <div class="card-title"><i class="fas fa-robot"></i> Trading Bot (Quick)</div>
                    <div class="bot-status">
                        <div class="status-dot" id="botStatusDot"></div>
                        <span class="bot-name" id="botName">AutoTrader v2</span>
                        <span class="bot-detail" id="botDetail">Idle</span>
                    </div>
                    <div class="bot-controls">
                        <button class="primary" id="botStartBtn"><i class="fas fa-play"></i> Start</button>
                        <button class="danger" id="botStopBtn"><i class="fas fa-stop"></i> Stop</button>
                        <button id="botConfigBtn"><i class="fas fa-cog"></i> Config</button>
                    </div>
                    <div style="margin-top:10px;font-size:12px;color:var(--text-secondary);">
                        <span id="botTradeCount">Trades: 0</span> &bull;
                        <span id="botWinRate">Win rate: 0%</span>
                    </div>
                </div>
                <div class="card">
                    <div class="card-title"><i class="fas fa-layer-group"></i> Strategies</div>
                    <div id="strategyList"></div>
                    <div class="strategy-add">
                        <input type="text" id="strategyInput" placeholder="New strategy name..." />
                        <button id="addStrategyBtn">+ Add</button>
                    </div>
                </div>
                <div class="card">
                    <div class="card-title"><i class="fas fa-credit-card"></i> Payments Portal</div>
                    <div class="payment-methods">
                        <div class="payment-method active" data-method="visa"><i class="fab fa-cc-visa"></i> Visa</div>
                        <div class="payment-method" data-method="mastercard"><i class="fab fa-cc-mastercard"></i> MC</div>
                        <div class="payment-method" data-method="paypal"><i class="fab fa-paypal"></i> PayPal</div>
                        <div class="payment-method" data-method="crypto"><i class="fab fa-bitcoin"></i> Crypto</div>
                    </div>
                    <div class="payment-amount">
                        <input type="number" id="paymentAmount" placeholder="Amount $" value="100" min="1" />
                        <button id="depositBtn"><i class="fas fa-plus-circle"></i> Deposit</button>
                    </div>
                    <div class="payment-history" id="paymentHistory">
                        <div class="entry"><span>Deposit via Visa</span><span class="amount credit">+$500.00</span></div>
                        <div class="entry"><span>Withdrawal to PayPal</span><span class="amount debit">-$200.00</span></div>
                        <div class="entry"><span>Deposit via Crypto</span><span class="amount credit">+$1,200.00</span></div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- ===== TAB: PROFILE ===== -->
    <div class="tab-content" id="tab-profile">
        <div class="profile-card">
            <div class="profile-avatar" id="profileAvatar">JD</div>
            <div class="profile-info">
                <div class="field"><label>Display Name</label><input type="text" id="profileName" value="John Doe" /></div>
                <div class="field"><label>Email</label><input type="email" id="profileEmail" value="john@trade.io" /></div>
                <div class="field"><label>Balance</label><div class="value" id="profileBalance">$10,000.00</div></div>
                <div class="field"><label>Total Profit</label><div class="value" id="profileProfit">+$0.00</div></div>
                <button id="updateProfileBtn" style="padding:8px 24px; background:var(--accent-blue); border:none; border-radius:8px; color:#fff; font-weight:600; cursor:pointer; transition:var(--transition); font-family:inherit;">Update Profile</button>
            </div>
        </div>
    </div>

    <!-- ===== TAB: BOTS ===== -->
    <div class="tab-content" id="tab-bots">
        <div class="bots-grid" id="botsGrid"></div>
    </div>

    <!-- ===== TAB: STRATEGIES ===== -->
    <div class="tab-content" id="tab-strategies">
        <div style="margin-bottom:16px; display:flex; gap:12px; flex-wrap:wrap;">
            <input type="text" id="newStrategyName" placeholder="Strategy name" style="background:var(--bg-secondary); border:1px solid var(--border-color); color:var(--text-primary); padding:8px 14px; border-radius:8px; font-family:inherit; flex:1; min-width:150px;" />
            <input type="text" id="newStrategyDesc" placeholder="Description" style="background:var(--bg-secondary); border:1px solid var(--border-color); color:var(--text-primary); padding:8px 14px; border-radius:8px; font-family:inherit; flex:1; min-width:150px;" />
            <button id="addStrategyFullBtn" style="padding:8px 20px; background:var(--accent-blue); border:none; border-radius:8px; color:#fff; font-weight:600; cursor:pointer; font-family:inherit;">Add Strategy</button>
        </div>
        <div class="strategies-grid" id="strategiesGrid"></div>
    </div>

    <!-- ===== TAB: WITHDRAWALS ===== -->
    <div class="tab-content" id="tab-withdrawals">
        <div class="withdrawal-card">
            <h3 style="margin-bottom:16px;">Request Withdrawal</h3>
            <div class="form-group">
                <label>Amount ($)</label>
                <input type="number" id="withdrawAmount" placeholder="Enter amount" min="1" />
            </div>
            <div class="form-group">
                <label>Method</label>
                <select id="withdrawMethod">
                    <option value="bank">Bank Transfer</option>
                    <option value="paypal">PayPal</option>
                    <option value="crypto">Cryptocurrency</option>
                </select>
            </div>
            <div class="form-group">
                <label>Account / Address</label>
                <input type="text" id="withdrawAccount" placeholder="Enter account details" />
            </div>
            <button id="requestWithdrawBtn">Request Withdrawal</button>
        </div>
        <div class="withdrawal-history" style="margin-top:20px;">
            <h3 style="margin-bottom:12px;">Withdrawal History</h3>
            <table>
                <thead><tr><th>Amount</th><th>Method</th><th>Status</th><th>Date</th></tr></thead>
                <tbody id="withdrawHistoryBody">
                    <tr><td>$200.00</td><td>PayPal</td><td class="status completed">Completed</td><td>2026-08-01</td></tr>
                    <tr><td>$150.00</td><td>Bank Transfer</td><td class="status pending">Pending</td><td>2026-08-03</td></tr>
                </tbody>
            </table>
        </div>
    </div>

    <!-- ===== NOTIFICATION ===== -->
    <div class="notification" id="notification">
        <button class="close-btn" id="notifClose">&times;</button>
        <div class="title" id="notifTitle">Notification</div>
        <div class="desc" id="notifDesc">This is a notification.</div>
    </div>
</div>

<!-- ============================================================ -->
<!-- ===== JAVASCRIPT ===== -->
<script>
    (function() {
        'use strict';

        // =========================================================
        // STATE
        // =========================================================
        const state = {
            balance: 100000,
            profit: 0,
            currentAsset: 'BTC',
            currentPrice: 45000,
            chartData: [],
            chartLabels: [],
            timeframe: '5m',
            tradeInProgress: false,
            bots: [
                { id: 'bot1', name: 'Scalper', active: false, config: { amount: 50, frequency: 5000, asset: 'BTC' }, trades: 0, wins: 0 },
                { id: 'bot2', name: 'Trend Follower', active: false, config: { amount: 80, frequency: 8000, asset: 'ETH' }, trades: 0, wins: 0 },
                { id: 'bot3', name: 'Grid Bot', active: false, config: { amount: 120, frequency: 12000, asset: 'SOL' }, trades: 0, wins: 0 }
            ],
            botIntervals: {},
            strategies: [
                { id: 's1', name: 'Scalper Pro', desc: 'High frequency scalping', status: 'active', params: { rsi: 30 } },
                { id: 's2', name: 'Trend Follower', desc: 'Uses moving averages', status: 'testing', params: { ma: 20 } },
                { id: 's3', name: 'Mean Reversion', desc: 'Bounce from extremes', status: 'inactive', params: { band: 2 } }
            ],
            profile: { name: 'Frank Rono', email: 'Frank@trade.io' },
            withdrawals: [
                { amount: 200, method: 'PayPal', status: 'completed', date: '2026-08-01' },
                { amount: 150, method: 'Bank Transfer', status: 'pending', date: '2026-08-03' }
            ],
            selectedMethod: 'visa',
            priceHistory: {},
            chartInstance: null,
            priceUpdateInterval: null,
        };

        const assetPrices = {
            BTC: 45000, ETH: 2800, EUR: 1.0850, GBP: 1.2650, XAU: 2050, SOL: 98,
        };

        // =========================================================
        // DOM REFS
        // =========================================================
        const $ = id => document.getElementById(id);
        const balanceDisplay = $('balanceDisplay');
        const profitDisplay = $('profitDisplay');
        const assetSelect = $('assetSelect');
        const chartAssetLabel = $('chartAssetLabel');
        const mainChartCanvas = $('mainChart');
        const tradeAmount = $('tradeAmount');
        const tradeDuration = $('tradeDuration');
        const btnCall = $('btnCall');
        const btnPut = $('btnPut');
        const tradeResult = $('tradeResult');
        const tickerBar = $('tickerBar');
        const botStatusDot = $('botStatusDot');
        const botDetail = $('botDetail');
        const botStartBtn = $('botStartBtn');
        const botStopBtn = $('botStopBtn');
        const botConfigBtn = $('botConfigBtn');
        const botTradeCount = $('botTradeCount');
        const botWinRate = $('botWinRate');
        const strategyList = $('strategyList');
        const strategyInput = $('strategyInput');
        const addStrategyBtn = $('addStrategyBtn');
        const paymentAmount = $('paymentAmount');
        const depositBtn = $('depositBtn');
        const paymentHistory = $('paymentHistory');
        const notif = $('notification');
        const notifTitle = $('notifTitle');
        const notifDesc = $('notifDesc');
        const notifClose = $('notifClose');
        const rsiValue = $('rsiValue');
        const macdValue = $('macdValue');
        const smaValue = $('smaValue');
        const volatilityValue = $('volatilityValue');
        const profileName = $('profileName');
        const profileEmail = $('profileEmail');
        const profileBalance = $('profileBalance');
        const profileProfit = $('profileProfit');
        const profileAvatar = $('profileAvatar');
        const updateProfileBtn = $('updateProfileBtn');
        const botsGrid = $('botsGrid');
        const strategiesGrid = $('strategiesGrid');
        const newStrategyName = $('newStrategyName');
        const newStrategyDesc = $('newStrategyDesc');
        const addStrategyFullBtn = $('addStrategyFullBtn');
        const withdrawAmount = $('withdrawAmount');
        const withdrawMethod = $('withdrawMethod');
        const withdrawAccount = $('withdrawAccount');
        const requestWithdrawBtn = $('requestWithdrawBtn');
        const withdrawHistoryBody = $('withdrawHistoryBody');

        // =========================================================
        // UTILITY
        // =========================================================
        function randomBetween(min, max) { return Math.random() * (max - min) + min; }
        function formatCurrency(val) { return val.toFixed(2); }
        function formatPrice(val) {
            if (val > 1000) return val.toFixed(2);
            if (val > 1) return val.toFixed(4);
            return val.toFixed(6);
        }
        function generatePrice(asset) {
            const base = assetPrices[asset] || 100;
            const volatility = asset === 'BTC' ? 0.0015 : asset === 'ETH' ? 0.002 : asset === 'SOL' ? 0.003 : 0.0008;
            const change = (Math.random() - 0.5) * 2 * volatility * base;
            let newPrice = (state.priceHistory[asset] || base) + change;
            const min = base * 0.95, max = base * 1.05;
            newPrice = Math.max(min, Math.min(max, newPrice));
            state.priceHistory[asset] = newPrice;
            if (asset === state.currentAsset) state.currentPrice = newPrice;
            return newPrice;
        }
        function getCurrentPrice(asset) { return state.priceHistory[asset] || assetPrices[asset] || 100; }

        // =========================================================
        // NOTIFICATION
        // =========================================================
        function showNotification(title, desc, type = 'info') {
            notifTitle.textContent = title;
            notifDesc.textContent = desc;
            notif.style.borderLeftColor = type === 'success' ? 'var(--accent-green)' :
                type === 'error' ? 'var(--accent-red)' : 'var(--accent-blue)';
            notif.classList.add('show');
            clearTimeout(notif._timer);
            notif._timer = setTimeout(() => notif.classList.remove('show'), 4000);
        }
        notifClose.addEventListener('click', () => notif.classList.remove('show'));

        // =========================================================
        // TICKER
        // =========================================================
        function renderTicker() {
            const assets = ['BTC', 'ETH', 'EUR', 'GBP', 'XAU', 'SOL'];
            tickerBar.innerHTML = assets.map(asset => {
                const price = getCurrentPrice(asset);
                const prev = state.priceHistory[asset + '_prev'] || price;
                const change = ((price - prev) / prev * 100);
                const up = change >= 0;
                const sym = asset === 'EUR' || asset === 'GBP' ? asset + '/USD' :
                    asset === 'XAU' ? 'XAU/USD' : asset + '/USD';
                return `<div class="ticker-item" data-asset="${asset}">
                    <span class="symbol">${sym}</span>
                    <span class="price">${formatPrice(price)}</span>
                    <span class="change ${up?'up':'down'}">${up?'+':''}${change.toFixed(2)}%</span>
                </div>`;
            }).join('');
            document.querySelectorAll('.ticker-item').forEach(el => {
                el.addEventListener('click', () => {
                    const asset = el.dataset.asset;
                    assetSelect.value = asset;
                    switchAsset(asset);
                });
            });
            assets.forEach(a => { state.priceHistory[a + '_prev'] = getCurrentPrice(a); });
        }
        function updateTicker() {
            ['BTC','ETH','EUR','GBP','XAU','SOL'].forEach(a => generatePrice(a));
            renderTicker();
        }

        // =========================================================
        // CHART
        // =========================================================
        function initChart() {
            const ctx = mainChartCanvas.getContext('2d');
            const labels = Array.from({length:60}, (_,i) => {
                const d = new Date(); d.setSeconds(d.getSeconds() - (60-i)*5); return d.toLocaleTimeString();
            });
            const data = Array.from({length:60}, () => {
                const base = getCurrentPrice(state.currentAsset);
                return base + (Math.random()-0.5)*0.02*base;
            });
            state.chartLabels = labels; state.chartData = data;
            state.chartInstance = new Chart(ctx, {
                type: 'line',
                data: {
                    labels, datasets: [{
                        label: state.currentAsset + '/USD',
                        data, borderColor: '#4a7aff',
                        backgroundColor: 'rgba(74,122,255,0.08)',
                        fill: true, tension: 0.4, pointRadius: 0, borderWidth: 2,
                    }]
                },
                options: {
                    responsive: true, maintainAspectRatio: false,
                    plugins: { legend: { display: false }, tooltip: { mode: 'index', intersect: false, backgroundColor: 'rgba(11,14,26,0.9)', borderColor: '#2a3466', borderWidth: 1, titleColor: '#f0f4ff', bodyColor: '#f0f4ff' } },
                    scales: {
                        x: { grid: { color: 'rgba(42,52,102,0.3)', drawBorder: false }, ticks: { color: '#5a6a9a', font: { size:10 }, maxTicksLimit:12 } },
                        y: { grid: { color: 'rgba(42,52,102,0.3)', drawBorder: false }, ticks: { color: '#5a6a9a', font: { size:10 } } }
                    },
                    interaction: { intersect: false, mode: 'index' }
                }
            });
        }
        function updateChart() {
            if (!state.chartInstance) return;
            const newPrice = getCurrentPrice(state.currentAsset);
            const prev = state.chartData[state.chartData.length-1] || newPrice;
            const change = (newPrice - prev)*0.6 + (Math.random()-0.5)*0.008*newPrice;
            const val = prev + change;
            state.chartData.push(val);
            if (state.chartData.length > 60) state.chartData.shift();
            const now = new Date();
            state.chartLabels.push(now.toLocaleTimeString());
            if (state.chartLabels.length > 60) state.chartLabels.shift();
            state.chartInstance.data.labels = state.chartLabels;
            state.chartInstance.data.datasets[0].data = state.chartData;
            state.chartInstance.update('none');
            updateIndicators();
        }
        function switchAsset(asset) {
            state.currentAsset = asset;
            assetSelect.value = asset;
            chartAssetLabel.textContent = asset + '/USD';
            state.currentPrice = getCurrentPrice(asset);
            const base = getCurrentPrice(asset);
            state.chartData = Array.from({length:60}, () => base + (Math.random()-0.5)*0.02*base);
            state.chartLabels = Array.from({length:60}, (_,i) => {
                const d = new Date(); d.setSeconds(d.getSeconds() - (60-i)*5); return d.toLocaleTimeString();
            });
            if (state.chartInstance) {
                state.chartInstance.data.labels = state.chartLabels;
                state.chartInstance.data.datasets[0].data = state.chartData;
                state.chartInstance.data.datasets[0].label = asset + '/USD';
                state.chartInstance.update();
            }
            updateIndicators();
            showNotification('Asset Changed', `Switched to ${asset}/USD`, 'info');
        }

        // =========================================================
        // INDICATORS
        // =========================================================
        function updateIndicators() {
            const data = state.chartData;
            if (data.length < 20) return;
            const changes = [];
            for (let i=1; i<data.length; i++) changes.push(data[i]-data[i-1]);
            const gains = changes.filter(c=>c>0), losses = changes.filter(c=>c<0);
            const avgGain = gains.length ? gains.reduce((a,b)=>a+b,0)/gains.length : 0;
            const avgLoss = losses.length ? Math.abs(losses.reduce((a,b)=>a+b,0))/losses.length : 0;
            const rs = avgLoss===0 ? 100 : avgGain/avgLoss;
            const rsi = 100 - (100/(1+rs));
            rsiValue.textContent = rsi.toFixed(1);
            rsiValue.className = 'value ' + (rsi>70?'bearish':rsi<30?'bullish':'neutral');
            const sma20 = data.slice(-20).reduce((a,b)=>a+b,0)/20;
            const sma50 = data.slice(-50).reduce((a,b)=>a+b,0)/50;
            const macd = sma20 - sma50;
            macdValue.textContent = macd>0?'Bullish':'Bearish';
            macdValue.className = 'value ' + (macd>0?'bullish':'bearish');
            smaValue.textContent = sma20.toFixed(2);
            smaValue.className = 'value neutral';
            const recent = data.slice(-20);
            const mean = recent.reduce((a,b)=>a+b,0)/recent.length;
            const variance = recent.reduce((a,b)=>a+Math.pow(b-mean,2),0)/recent.length;
            const vol = Math.sqrt(variance)/mean*100;
            volatilityValue.textContent = vol.toFixed(2)+'%';
            volatilityValue.className = 'value ' + (vol>1.5?'bearish':vol<0.5?'bullish':'neutral');
        }

        // =========================================================
        // TRADING
        // =========================================================
        function executeTrade(direction) {
            if (state.tradeInProgress) {
                showNotification('Trade in progress', 'Please wait.', 'error'); return;
            }
            const amount = parseFloat(tradeAmount.value);
            if (isNaN(amount) || amount <=0) { showNotification('Invalid amount','','error'); return; }
            if (amount > state.balance) { showNotification('Insufficient balance', `Balance $${formatCurrency(state.balance)}`, 'error'); return; }
            state.tradeInProgress = true;
            btnCall.disabled = true; btnPut.disabled = true;
            const duration = parseInt(tradeDuration.value);
            const entryPrice = state.currentPrice;
            const asset = state.currentAsset;
            tradeResult.textContent = `⏳ Processing ${direction} trade on ${asset}/USD at ${formatPrice(entryPrice)}...`;
            tradeResult.className = 'trade-result pending';
            state.balance -= amount;
            updateBalance();
            const win = Math.random() > 0.45;
            const payout = win ? amount * 1.85 : 0;
            setTimeout(() => {
                state.tradeInProgress = false;
                btnCall.disabled = false; btnPut.disabled = false;
                if (win) {
                    state.balance += payout;
                    state.profit += payout - amount;
                    tradeResult.textContent = `✅ WIN! ${direction} on ${asset}/USD. Payout: $${formatCurrency(payout)}`;
                    tradeResult.className = 'trade-result win';
                    showNotification('Trade Won!', `You won $${formatCurrency(payout)} on ${asset}/USD`, 'success');
                } else {
                    tradeResult.textContent = `❌ LOSS! ${direction} on ${asset}/USD. Lost: $${formatCurrency(amount)}`;
                    tradeResult.className = 'trade-result loss';
                    showNotification('Trade Lost', `You lost $${formatCurrency(amount)} on ${asset}/USD`, 'error');
                }
                updateBalance();
                profitDisplay.textContent = (state.profit>=0?'+':'') + '$' + formatCurrency(state.profit);
                profitDisplay.style.color = state.profit>=0?'var(--accent-green)':'var(--accent-red)';
            }, duration * 1000);
        }
        btnCall.addEventListener('click', ()=>executeTrade('CALL'));
        btnPut.addEventListener('click', ()=>executeTrade('PUT'));

        // =========================================================
        // BALANCE / PROFILE
        // =========================================================
        function updateBalance() {
            balanceDisplay.textContent = '$' + formatCurrency(state.balance);
            profileBalance.textContent = '$' + formatCurrency(state.balance);
            profileProfit.textContent = (state.profit>=0?'+':'') + '$' + formatCurrency(state.profit);
            profileProfit.style.color = state.profit>=0?'var(--accent-green)':'var(--accent-red)';
        }
        updateProfileBtn.addEventListener('click', () => {
            const name = profileName.value.trim();
            const email = profileEmail.value.trim();
            if (name) state.profile.name = name;
            if (email) state.profile.email = email;
            const initial = name ? name.charAt(0).toUpperCase() : 'U';
            profileAvatar.textContent = initial;
            document.querySelector('.user-avatar').textContent = initial;
            showNotification('Profile Updated', 'Your profile has been updated.', 'success');
        });

        // =========================================================
        // BOTS (Multiple)
        // =========================================================
        function renderBots() {
            botsGrid.innerHTML = state.bots.map(bot => `
                <div class="bot-card" data-id="${bot.id}">
                    <div class="bot-header">
                        <h4><i class="fas fa-robot"></i> ${bot.name}</h4>
                        <div class="bot-toggle ${bot.active?'active':''}" data-id="${bot.id}">
                            <div class="slider"></div>
                        </div>
                    </div>
                    <div class="bot-settings">
                        <div class="setting"><span>Amount</span><input type="number" class="bot-amount" value="${bot.config.amount}" data-id="${bot.id}" /></div>
                        <div class="setting"><span>Frequency (ms)</span><input type="number" class="bot-frequency" value="${bot.config.frequency}" data-id="${bot.id}" /></div>
                        <div class="setting"><span>Asset</span>
                            <select class="bot-asset" data-id="${bot.id}">
                                ${['BTC','ETH','EUR','GBP','XAU','SOL'].map(a => `<option value="${a}" ${bot.config.asset===a?'selected':''}>${a}</option>`).join('')}
                            </select>
                        </div>
                    </div>
                    <div class="bot-status-text">Trades: ${bot.trades} | Wins: ${bot.wins} | Win Rate: ${bot.trades>0?((bot.wins/bot.trades)*100).toFixed(1):0}%</div>
                </div>
            `).join('');

            document.querySelectorAll('.bot-toggle').forEach(el => {
                el.addEventListener('click', function() {
                    const id = this.dataset.id;
                    const bot = state.bots.find(b => b.id === id);
                    if (!bot) return;
                    bot.active = !bot.active;
                    if (bot.active) { startBot(bot); }
                    else { stopBot(bot); }
                    renderBots();
                });
            });
            document.querySelectorAll('.bot-amount, .bot-frequency, .bot-asset').forEach(el => {
                el.addEventListener('change', function() {
                    const id = this.dataset.id;
                    const bot = state.bots.find(b => b.id === id);
                    if (!bot) return;
                    if (this.classList.contains('bot-amount')) bot.config.amount = parseFloat(this.value) || 50;
                    else if (this.classList.contains('bot-frequency')) bot.config.frequency = parseInt(this.value) || 5000;
                    else if (this.classList.contains('bot-asset')) bot.config.asset = this.value;
                });
            });
        }

        function startBot(bot) {
            if (state.botIntervals[bot.id]) clearInterval(state.botIntervals[bot.id]);
            state.botIntervals[bot.id] = setInterval(() => {
                if (!bot.active) return;
                const dir = Math.random() > 0.5 ? 'CALL' : 'PUT';
                const amount = bot.config.amount;
                const asset = bot.config.asset;
                const win = Math.random() > 0.45;
                const payout = win ? amount * 1.85 : 0;
                bot.trades++;
                if (win) { bot.wins++; state.balance += payout; state.profit += payout - amount; }
                else { state.balance -= amount; state.profit -= amount; }
                updateBalance();
                profitDisplay.textContent = (state.profit>=0?'+':'') + '$' + formatCurrency(state.profit);
                profitDisplay.style.color = state.profit>=0?'var(--accent-green)':'var(--accent-red)';
                if (bot.id === 'bot1') {
                    botTradeCount.textContent = 'Trades: ' + bot.trades;
                    const rate = bot.trades>0 ? (bot.wins/bot.trades*100) : 0;
                    botWinRate.textContent = 'Win rate: ' + rate.toFixed(1) + '%';
                }
                showNotification(`Bot ${bot.name} ${win?'WON':'LOST'}`, `${dir} on ${asset} for $${amount} → ${win?'+':'-'}$${formatCurrency(win?payout:amount)}`, win?'success':'error');
                renderBots();
            }, bot.config.frequency);
            showNotification(`Bot ${bot.name} started`, `Trading ${bot.config.asset} with $${bot.config.amount}`, 'success');
        }

        function stopBot(bot) {
            if (state.botIntervals[bot.id]) {
                clearInterval(state.botIntervals[bot.id]);
                delete state.botIntervals[bot.id];
            }
            showNotification(`Bot ${bot.name} stopped`, '', 'info');
        }

        // =========================================================
        // STRATEGIES (full)
        // =========================================================
        function renderStrategiesFull() {
            strategiesGrid.innerHTML = state.strategies.map(s => `
                <div class="strategy-card" data-id="${s.id}">
                    <div class="strategy-header">
                        <h4>${s.name}</h4>
                        <span class="badge ${s.status}">${s.status.charAt(0).toUpperCase()+s.status.slice(1)}</span>
                    </div>
                    <div class="strategy-desc">${s.desc}</div>
                    <div class="strategy-params">
                        ${Object.entries(s.params).map(([k,v]) => `<span>${k}: ${v}</span>`).join('')}
                    </div>
                    <div class="strategy-actions">
                        <button class="active-btn" data-id="${s.id}" data-action="activate">Activate</button>
                        <button class="inactive-btn" data-id="${s.id}" data-action="deactivate">Deactivate</button>
                        <button data-id="${s.id}" data-action="delete" style="border-color:var(--accent-red);color:var(--accent-red);">Delete</button>
                    </div>
                </div>
            `).join('');

            document.querySelectorAll('#strategiesGrid .strategy-actions button').forEach(btn => {
                btn.addEventListener('click', function() {
                    const id = this.dataset.id;
                    const action = this.dataset.action;
                    const strategy = state.strategies.find(s => s.id === id);
                    if (!strategy) return;
                    if (action === 'activate') { strategy.status = 'active'; showNotification('Strategy Activated', `${strategy.name} is now active.`, 'success'); }
                    else if (action === 'deactivate') { strategy.status = 'inactive'; showNotification('Strategy Deactivated', `${strategy.name} is now inactive.`, 'info'); }
                    else if (action === 'delete') { state.strategies = state.strategies.filter(s => s.id !== id); showNotification('Strategy Deleted', `${strategy.name} removed.`, 'error'); }
                    renderStrategiesFull();
                    renderStrategiesDashboard();
                });
            });
        }

        function renderStrategiesDashboard() {
            const statusMap = { active: '<span class="badge active">Active</span>', testing: '<span class="badge testing">Testing</span>', inactive: '<span class="badge inactive">Inactive</span>' };
            strategyList.innerHTML = state.strategies.map(s =>
                `<div class="strategy-item"><span class="name">${s.name}</span> ${statusMap[s.status] || statusMap.inactive}</div>`
            ).join('');
        }

        addStrategyBtn.addEventListener('click', () => {
            const name = strategyInput.value.trim();
            if (!name) { showNotification('Error','Enter a name.','error'); return; }
            state.strategies.push({ id: 's'+Date.now(), name, desc: 'Custom strategy', status: 'inactive', params: {} });
            strategyInput.value = '';
            renderStrategiesFull();
            renderStrategiesDashboard();
            showNotification('Strategy Added', `"${name}" added.`, 'success');
        });
        addStrategyFullBtn.addEventListener('click', () => {
            const name = newStrategyName.value.trim();
            const desc = newStrategyDesc.value.trim();
            if (!name) { showNotification('Error','Enter a name.','error'); return; }
            state.strategies.push({ id: 's'+Date.now(), name, desc: desc || 'Custom strategy', status: 'inactive', params: {} });
            newStrategyName.value = ''; newStrategyDesc.value = '';
            renderStrategiesFull();
            renderStrategiesDashboard();
            showNotification('Strategy Added', `"${name}" added.`, 'success');
        });

        // =========================================================
        // PAYMENTS (Deposit)
        // =========================================================
        document.querySelectorAll('.payment-method').forEach(el => {
            el.addEventListener('click', function() {
                document.querySelectorAll('.payment-method').forEach(m => m.classList.remove('active'));
                this.classList.add('active');
                state.selectedMethod = this.dataset.method;
            });
        });

        depositBtn.addEventListener('click', () => {
            const amount = parseFloat(paymentAmount.value);
            if (isNaN(amount) || amount <=0) { showNotification('Invalid amount','','error'); return; }
            state.balance += amount;
            updateBalance();
            const method = state.selectedMethod.charAt(0).toUpperCase() + state.selectedMethod.slice(1);
            const entry = document.createElement('div');
            entry.className = 'entry';
            entry.innerHTML = `<span>Deposit via ${method}</span><span class="amount credit">+$${formatCurrency(amount)}</span>`;
            paymentHistory.prepend(entry);
            if (paymentHistory.children.length > 10) paymentHistory.removeChild(paymentHistory.lastChild);
            showNotification('Deposit Successful', `$${formatCurrency(amount)} added via ${method}`, 'success');
            paymentAmount.value = '100';
        });

        // =========================================================
        // WITHDRAWALS
        // =========================================================
        function renderWithdrawals() {
            withdrawHistoryBody.innerHTML = state.withdrawals.map(w =>
                `<tr><td>$${formatCurrency(w.amount)}</td><td>${w.method}</td><td class="status ${w.status}">${w.status.charAt(0).toUpperCase()+w.status.slice(1)}</td><td>${w.date}</td></tr>`
            ).join('');
        }

        requestWithdrawBtn.addEventListener('click', () => {
            const amount = parseFloat(withdrawAmount.value);
            const method = withdrawMethod.value;
            const account = withdrawAccount.value.trim();
            if (isNaN(amount) || amount <=0) { showNotification('Invalid amount','','error'); return; }
            if (amount > state.balance) { showNotification('Insufficient balance', `Balance $${formatCurrency(state.balance)}`, 'error'); return; }
            if (!account) { showNotification('Error','Please enter account details.','error'); return; }
            state.balance -= amount;
            updateBalance();
            state.withdrawals.unshift({
                amount, method: method.charAt(0).toUpperCase()+method.slice(1),
                status: 'completed', date: new Date().toISOString().slice(0,10)
            });
            renderWithdrawals();
            showNotification('Withdrawal Requested', `$${formatCurrency(amount)} via ${method} completed.`, 'info');
            withdrawAmount.value = ''; withdrawAccount.value = '';
        });

        // =========================================================
        // TABS
        // =========================================================
        document.querySelectorAll('.tab-nav button').forEach(btn => {
            btn.addEventListener('click', function() {
                document.querySelectorAll('.tab-nav button').forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                const tab = this.dataset.tab;
                document.querySelectorAll('.tab-content').forEach(t => t.classList.remove('active'));
                document.getElementById('tab-'+tab).classList.add('active');
            });
        });

        // =========================================================
        // TIMEFRAME BUTTONS
        // =========================================================
        document.querySelectorAll('.chart-timeframes button').forEach(btn => {
            btn.addEventListener('click', function() {
                document.querySelectorAll('.chart-timeframes button').forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                state.timeframe = this.dataset.tf;
                showNotification('Timeframe Changed', `Switched to ${this.textContent}`, 'info');
            });
        });

        // =========================================================
        // ASSET SELECT
        // =========================================================
        assetSelect.addEventListener('change', () => switchAsset(assetSelect.value));

        // =========================================================
        // BOT QUICK CONTROL (Dashboard)
        // =========================================================
        const quickBot = state.bots.find(b => b.id === 'bot1');

        botStartBtn.addEventListener('click', () => {
            if (!quickBot) return;
            if (!quickBot.active) {
                quickBot.active = true;
                startBot(quickBot);
                botStatusDot.className = 'status-dot active';
                botDetail.textContent = 'Running';
                renderBots();
            }
        });
        botStopBtn.addEventListener('click', () => {
            if (quickBot && quickBot.active) {
                quickBot.active = false;
                stopBot(quickBot);
                botStatusDot.className = 'status-dot';
                botDetail.textContent = 'Idle';
                renderBots();
            }
        });
        botConfigBtn.addEventListener('click', () => {
            showNotification('Bot Config', 'Risk: Medium | Strategy: Scalp | Max Trades: 10/hr', 'info');
        });

        // =========================================================
        // INIT
        // =========================================================
        function init() {
            Object.keys(assetPrices).forEach(key => {
                state.priceHistory[key] = assetPrices[key];
                state.priceHistory[key+'_prev'] = assetPrices[key];
            });
            state.currentPrice = assetPrices.BTC;

            renderTicker();
            initChart();
            updateBalance();
            renderStrategiesDashboard();
            renderStrategiesFull();
            renderBots();
            renderWithdrawals();

            state.priceUpdateInterval = setInterval(() => {
                updateTicker();
                updateChart();
            }, 1500);

            setTimeout(updateIndicators, 500);
            showNotification('Welcome to Trade.io', 'Full-featured trading platform ready.', 'info');
        }

        window.addEventListener('beforeunload', () => {
            if (state.priceUpdateInterval) clearInterval(state.priceUpdateInterval);
            Object.values(state.botIntervals).forEach(i => clearInterval(i));
        });

        init();
    })();
</script>
</body>
</html>
EOF

echo "[4/4] Starting HTTP server on port 8080..."
echo ""
echo "=================================================="
echo "  Trade.io is now running!"
echo "  Access it from your browser at:"
echo ""

IP=$(ifconfig wlan0 2>/dev/null | grep -o 'inet [0-9.]*' | cut -d' ' -f2)
if [ -z "$IP" ]; then
    IP="127.0.0.1"
fi

echo "  http://$IP:8080"
echo "  (or http://localhost:8080)"
echo ""
echo "  Press Ctrl+C to stop the server."
echo "=================================================="

python3 -m http.server 8080
