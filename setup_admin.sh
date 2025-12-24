#!/bin/bash

# MarketMate - Admin Setup Script
# This script creates an admin user in Firebase Realtime Database

echo "🔧 MarketMate Admin Setup"
echo "========================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if user is logged into Firebase
if ! firebase --version &> /dev/null; then
    echo -e "${RED}❌ Firebase CLI not found. Please install it first:${NC}"
    echo "npm install -g firebase-tools"
    exit 1
fi

echo -e "${GREEN}✅ Firebase CLI found${NC}"
echo ""

# Get user input
echo "📝 Admin User Information"
echo "------------------------"
echo ""

read -p "Enter your email (used for login): " ADMIN_EMAIL
read -p "Enter admin name (e.g., 'System Administrator'): " ADMIN_NAME

echo ""
echo -e "${YELLOW}⚠️  Important: You need to get your User ID from the app${NC}"
echo "To find your User ID:"
echo "1. Run the app and login with the email: $ADMIN_EMAIL"
echo "2. Check the console logs for 'User ID:' or 'userId:'"
echo "3. OR check Firebase Console > Realtime Database > users node"
echo ""
read -p "Enter your User ID: " USER_ID

if [ -z "$USER_ID" ]; then
    echo -e "${RED}❌ User ID is required!${NC}"
    exit 1
fi

# Generate timestamp
TIMESTAMP=$(date +%s)000

# Create admin JSON
ADMIN_ID="admin_$(date +%s)"

echo ""
echo "📄 Creating admin data..."
echo ""

# Create temporary JSON file
cat > /tmp/admin_data.json << EOF
{
  "admins": {
    "$ADMIN_ID": {
      "userId": "$USER_ID",
      "email": "$ADMIN_EMAIL",
      "name": "$ADMIN_NAME",
      "role": "super_admin",
      "permissions": [
        "verify_agents",
        "manage_users",
        "manage_requests",
        "view_analytics",
        "manage_payout",
        "system_settings",
        "view_logs",
        "send_notifications"
      ],
      "isActive": true,
      "createdAt": $TIMESTAMP,
      "lastLoginAt": null
    }
  }
}
EOF

echo -e "${GREEN}✅ Admin data created${NC}"
echo ""
echo "📋 Admin Details:"
echo "  ID:          $ADMIN_ID"
echo "  User ID:     $USER_ID"
echo "  Email:       $ADMIN_EMAIL"
echo "  Name:        $ADMIN_NAME"
echo "  Role:        super_admin"
echo "  Permissions: All (8)"
echo ""

# Display JSON for manual entry
echo -e "${YELLOW}📤 Next Steps:${NC}"
echo ""
echo "Option 1 - Manual Entry (Recommended for now):"
echo "----------------------------------------------"
echo "1. Go to Firebase Console: https://console.firebase.google.com"
echo "2. Select your 'marketmate' project"
echo "3. Click 'Realtime Database' in the left menu"
echo "4. Click the '+' icon next to the root to add a new node"
echo "5. Name: admins"
echo "6. Click '+' next to 'admins' to add your admin entry"
echo "7. Copy and paste the data below:"
echo ""
echo "Admin ID (node name): $ADMIN_ID"
echo ""
echo "Fields to add:"
echo "  userId:       $USER_ID"
echo "  email:        $ADMIN_EMAIL"
echo "  name:         $ADMIN_NAME"
echo "  role:         super_admin"
echo "  isActive:     true (boolean)"
echo "  createdAt:    $TIMESTAMP (number)"
echo "  lastLoginAt:  null"
echo ""
echo "For permissions array, add these items (0-7):"
echo "  0: verify_agents"
echo "  1: manage_users"
echo "  2: manage_requests"
echo "  3: view_analytics"
echo "  4: manage_payout"
echo "  5: system_settings"
echo "  6: view_logs"
echo "  7: send_notifications"
echo ""
echo -e "${YELLOW}----------------------------------------${NC}"
echo ""
echo "Option 2 - Using Firebase CLI (Advanced):"
echo "------------------------------------------"
echo "Run this command after logging in to Firebase:"
echo ""
echo "firebase database:set /admins/$ADMIN_ID -y /tmp/admin_data.json"
echo ""
echo -e "${GREEN}✅ Admin setup data ready!${NC}"
echo ""
echo "JSON file saved to: /tmp/admin_data.json"
echo ""
