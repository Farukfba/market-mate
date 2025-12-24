# 🚀 Admin Setup - Quick Start Guide

This guide will help you create an admin user and access the Admin Dashboard in **3 simple steps**.

---

## ✅ Step 1: Get Your User ID

The app now displays your User ID in the Profile tab with a copy button.

**How to get it:**

1. **Run the app:**
   ```bash
   flutter run
   ```

2. **Login** with your account (or create one if you haven't)

3. **Go to Profile tab** (bottom navigation)

4. **Copy your User ID:**
   - You'll see a gray box showing your User ID
   - Click the copy icon (📋) to copy it to clipboard
   - **Save this ID** - you'll need it in the next step!

Example User ID format: `user_1234567890123`

---

## ✅ Step 2: Create Admin Entry in Firebase

Now you'll create an admin record in Firebase Realtime Database.

### Option A: Using Firebase Console (Recommended - Easiest)

1. **Open Firebase Console:**
   - Go to: https://console.firebase.google.com
   - Select your **MarketMate** project

2. **Navigate to Realtime Database:**
   - Click "Realtime Database" in left sidebar
   - You should see your data (users, requests, etc.)

3. **Create the `admins` node:**
   - Click the **+** icon next to the root (top level)
   - Enter name: `admins`
   - Click **Add**

4. **Create your admin entry:**
   - Click the **+** icon next to `admins`
   - Enter name: `admin_1` (or any unique ID like `admin_yourname`)
   - Click **Add**

5. **Add admin fields** (click + next to your admin entry for each):

   | Field Name | Type | Value |
   |------------|------|-------|
   | `userId` | string | **YOUR_USER_ID_FROM_STEP_1** |
   | `email` | string | your_email@example.com |
   | `name` | string | Your Name |
   | `role` | string | `super_admin` |
   | `isActive` | boolean | ✅ true |
   | `createdAt` | number | Current timestamp (e.g., `1704067200000`) |
   | `lastLoginAt` | null | null |

6. **Add permissions array:**
   - Click **+** next to your admin entry
   - Enter name: `permissions`
   - Click **Add**
   - Now add each permission as an array item (click + next to permissions):
     - `0`: `verify_agents`
     - `1`: `manage_users`
     - `2`: `manage_requests`
     - `3`: `view_analytics`
     - `4`: `manage_payout`
     - `5`: `system_settings`
     - `6`: `view_logs`
     - `7`: `send_notifications`

7. **Verify your data looks like this:**
   ```
   admins
   └── admin_1
       ├── userId: "user_1234567890123"
       ├── email: "your@email.com"
       ├── name: "Your Name"
       ├── role: "super_admin"
       ├── isActive: true
       ├── createdAt: 1704067200000
       ├── lastLoginAt: null
       └── permissions
           ├── 0: "verify_agents"
           ├── 1: "manage_users"
           ├── 2: "manage_requests"
           ├── 3: "view_analytics"
           ├── 4: "manage_payout"
           ├── 5: "system_settings"
           ├── 6: "view_logs"
           └── 7: "send_notifications"
   ```

### Option B: Using Setup Script (Alternative)

If you prefer a guided script:

```bash
./setup_admin.sh
```

Follow the prompts and it will help you create the admin entry.

---

## ✅ Step 3: Access Admin Dashboard

The app automatically detects admin users and shows a special button!

1. **Hot reload the app** (press `r` in terminal where flutter is running)
   - Or stop and restart: `flutter run`

2. **Go to Profile tab** (bottom navigation)

3. **Look for the Admin Dashboard button:**
   - If you're an admin, you'll see a **purple gradient button**
   - It says "Admin Dashboard" with a shield icon 🛡️
   - Located above the menu items

4. **Tap the button** to enter Admin Dashboard!

5. **Explore Admin Features:**
   - View system statistics
   - Verify pending agents
   - Manage users (coming soon)
   - View analytics (coming soon)

---

## 🎉 You're Done!

You now have full admin access to MarketMate!

### What You Can Do Now:

✅ **View Statistics** - See total users, agents, requests, revenue  
✅ **Verify Agents** - Approve or reject agent applications  
✅ **Manage System** - Control users, requests, and settings  
✅ **Monitor Activity** - Track system health and performance  

---

## 🔍 Troubleshooting

### "No Admin Dashboard button appears"

**Possible causes:**
1. **Wrong User ID** - Make sure the `userId` in Firebase matches EXACTLY
2. **Firebase not synced** - Wait a few seconds, then hot reload
3. **Typo in role** - Must be exactly `super_admin` (lowercase, underscore)
4. **isActive is false** - Set it to `true` (boolean, not string)

**Solution:**
- Go to Firebase Console
- Check `admins/admin_1/userId` matches your copied User ID
- Check `admins/admin_1/role` is `super_admin`
- Check `admins/admin_1/isActive` is boolean `true`
- Hot reload app

### "Statistics show zero"

This is normal if you just set up the app! Statistics are calculated from actual data.

**To populate data:**
1. Create another user account (different email)
2. Create agent application
3. Create some delivery requests
4. Statistics will update automatically

### "Can't access Firebase Console"

Make sure you:
1. Are logged into the correct Google account
2. Have been added as an editor/owner of the project
3. Selected the right project from the dropdown

---

## 📚 Next Steps

Once you have admin access:

1. **Test Agent Verification:**
   - Create a test agent account
   - Submit verification documents
   - Approve it from admin dashboard

2. **Explore Features:**
   - Check the guide: `ADMIN_DASHBOARD_GUIDE.md`
   - Test different admin actions
   - Monitor audit logs

3. **Add More Admins:**
   - Repeat this process for other team members
   - Use `admin` role for limited permissions
   - Use `moderator` role for basic access

---

## 🔐 Security Notes

⚠️ **Important:**
- **Never share** your User ID publicly
- **Don't create admin accounts** for untrusted users
- **super_admin** has full access - use wisely
- **Audit logs** track all admin actions

For production:
- Use Firebase Security Rules to protect admin data
- Implement IP whitelist for admin access
- Enable two-factor authentication
- Regular security audits

---

## 📞 Need Help?

If you encounter issues:
1. Check Firebase Console for data accuracy
2. Review app console logs for errors
3. Verify Flutter dependencies are installed
4. Check `ADMIN_DASHBOARD_GUIDE.md` for detailed docs

---

**Happy Administrating! 🎊**
