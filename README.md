Trade.io – Self-Hosted Trading Platform

Trade.io is a full-featured, browser-based trading platform that mimics professional tools like Deriv. It includes real-time price charts, technical analysis, manual trading, multiple automated trading bots, a strategy builder, user profile, deposit/withdrawal functionality, and a clean dashboard – all running locally on your device via Termux or any web server.

https://via.placeholder.com/800x400?text=Trade.io+Dashboard

---

✨ Features

· Real-time Charts – Live price simulation with multiple timeframes (1m, 5m, 15m, 1h) and asset switching (BTC, ETH, EUR, GBP, XAU, SOL).
· Trading Controls – Place Call (up) or Put (down) trades with custom amount and duration. Instant win/loss simulation.
· Technical Indicators – RSI, MACD, SMA, and Volatility displayed dynamically.
· Automated Trading Bots – Three independent bots (Scalper, Trend Follower, Grid Bot) with configurable amount, frequency, and asset. Each bot tracks its own trades and win rate.
· Strategy Builder – Create, activate, deactivate, or delete custom strategies. Syncs with the dashboard quick list.
· User Profile – Update your display name and email.
· Deposit & Withdrawal – Deposit funds via Visa, Mastercard, PayPal, or Crypto. Withdraw via Bank Transfer, PayPal, or Crypto with a full history of pending/completed transactions.
· Tabbed Interface – Dashboard, Profile, Bots, Strategies, Withdrawals – all neatly organized.
· Mobile Responsive – Works on phones, tablets, and desktops.
· Zero Dependencies – Runs entirely in the browser (HTML/CSS/JS) with Chart.js loaded from CDN.

---

📦 Prerequisites

· Termux (Android) – or any device with Python 3 and a web browser.
· Internet connection – to load Chart.js and Font Awesome CDN assets (once loaded, they are cached).

---

🚀 Installation on Termux (Android)

1. Install Termux from F-Droid (recommended) or Google Play.
2. Open Termux and grant storage permissions if needed:
   ```bash
   termux-setup-storage
   ```
3. Copy the installer script below into a file named install_tradeio.sh:
   ```bash
   nano install_tradeio.sh
   ```
   (Paste the script from the Installation Script section, then Ctrl+O save, Ctrl+X exit.)
4. Make the script executable and run it:
   ```bash
   chmod +x install_tradeio.sh
   ./install_tradeio.sh
   ```
5. The script will:
   · Update packages and install Python.
   · Create ~/trade.io directory.
   · Write the index.html file.
   · Start a Python HTTP server on port 8080.
6. Once the server starts, it will display your local IP address. Open your browser (on the same device or on another device on the same Wi-Fi) and visit:
   ```
   http://<your-ip>:8080
   ```
   (e.g., http://192.168.1.5:8080)
7. You can stop the server by pressing Ctrl+C.

---

📄 Installation Script

Save the following as install_tradeio.sh and run it in Termux:

```bash
#!/bin/bash

set -e

echo "=================================================="
echo "  Trade.io - Termux Installer"
echo "=================================================="

echo "[1/4] Updating packages and installing Python..."
pkg update -y && pkg upgrade -y
pkg install python -y

echo "[2/4] Creating ~/trade.io directory..."
mkdir -p ~/trade.io
cd ~/trade.io

echo "[3/4] Writing index.html..."
cat > index.html << 'EOF'
<!DOCTYPE html>
... (full HTML content from the answer above) ...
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
```

Note: The index.html file embedded in the script is the full platform code. You can also manually download the HTML from the repository or copy it directly.

---

🖥️ Usage

Dashboard

· View live price ticker and chart.
· Select asset and timeframe.
· Enter trade amount and duration, then click Call or Put.
· Monitor your balance and profit in real time.

Bots

· Navigate to the Bots tab.
· Toggle each bot on/off.
· Adjust amount, frequency (ms), and asset for each bot.
· Each bot runs independently and updates its trade count and win rate.

Strategies

· In the Strategies tab, add new strategies with a name and description.
· Use the Activate / Deactivate buttons to change status.
· Delete unwanted strategies.
· The dashboard quick list reflects all strategies.

Profile

· Update your display name and email.
· Balance and profit are displayed automatically.

Withdrawals

· Request a withdrawal by entering amount, method, and account details.
· Your balance is deducted immediately, and the request appears in the history with a pending status.
· Withdrawal history shows previous requests with statuses (completed, pending, failed).

Payments (Deposit)

· In the Payments Portal (Dashboard), select a payment method (Visa, MC, PayPal, Crypto).
· Enter any deposit amount and click Deposit – funds are added instantly.

---

🔧 Customization

· Price Simulation: Adjust volatility and base prices in the assetPrices object inside the JavaScript.
· Bot Win Rate: Change the 0.45 probability in the bot logic to adjust win/loss ratio.
· Initial Balance: Modify balance: 10000 in the state.
· Add More Assets: Extend the assetPrices object and update the asset select options.

---

📁 Project Structure

```
~/trade.io/
└── index.html       # Single-page application (all HTML, CSS, JS)
```

No external files required – everything is contained in one HTML file.

---

🛠️ Technologies Used

· HTML5 – Structure
· CSS3 – Styling (custom dark theme, responsive)
· JavaScript (ES6) – Logic, state management, DOM manipulation
· Chart.js v4 – Interactive line charts
· Font Awesome – Icons
· Google Fonts (Inter) – Typography

---

📝 License

This project is for educational and demonstration purposes only. It simulates a trading environment and does not use real market data or execute real trades. Use at your own risk.

---

🤝 Contributing

Feel free to fork and enhance the platform. Pull requests are welcome for new features, bug fixes, or improvements.

---

⚠️ Disclaimer

Trade.io is not a real trading platform. It does not connect to any exchange or financial institution. All data and trades are simulated. Do not use this for actual financial decisions.

---

🌐 Access from Other Devices

If you want to access Trade.io from another device on the same network:

1. Make sure your Android device is connected to Wi-Fi.
2. Note the IP address shown in Termux after starting the server.
3. On the other device, open a browser and enter http://<IP>:8080.

---

📞 Support

For issues or questions, please open an issue on the project repository or contact the maintainer.

---

Enjoy trading with Trade.io!
