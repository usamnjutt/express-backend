#!/bin/bash

echo "🚀 DEPLOYING EXPRESS BACKEND"
echo "============================"

APP_NAME="express-backend"
APP_DIR="/var/www/$APP_NAME"
PORT=3000

# Create app directory
sudo mkdir -p $APP_DIR
sudo chown -R $USER:$USER $APP_DIR

# Copy files
echo "📋 Copying application files..."
cp -r * $APP_DIR/ 2>/dev/null
cp -r .[^.]* $APP_DIR/ 2>/dev/null || true

# Install dependencies
echo "📦 Installing dependencies..."
cd $APP_DIR
npm install --production

# Create systemd service
echo "🔧 Creating systemd service..."
sudo tee /etc/systemd/system/$APP_NAME.service << EOS
[Unit]
Description=Express Backend API
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$APP_DIR
ExecStart=/usr/bin/node $APP_DIR/index.js
Restart=always
Environment=NODE_ENV=production
Environment=PORT=$PORT

[Install]
WantedBy=multi-user.target
EOS

# Start service
sudo systemctl daemon-reload
sudo systemctl enable $APP_NAME
sudo systemctl restart $APP_NAME

# Show status
sudo systemctl status $APP_NAME --no-pager

# Test
echo ""
echo "🌐 Testing API..."
sleep 3
curl -s http://localhost:$PORT/ || echo "Waiting for service..."

echo ""
echo "✅ DEPLOYMENT COMPLETE!"
echo "📁 Location: $APP_DIR"
echo "🌐 API URL: http://localhost:$PORT/"
echo "📋 Logs: sudo journalctl -u $APP_NAME -f"
