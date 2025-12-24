# Admin Dashboard Access Guide

## 📋 Overview

The MarketMate admin dashboard allows authorized users to:
- ✅ Verify and approve/reject agent applications
- 👥 Manage users (suspend/unsuspend)
- 📊 View system statistics and analytics
- 🚚 Monitor active requests
- 📝 Track admin actions (audit log)

---

## 🔐 Step 1: Create Admin User in Firebase

### Option A: Using Firebase Console (Recommended)

1. **Go to Firebase Realtime Database**
   - Open https://console.firebase.google.com
   - Select your `marketmate` project
   - Click **Realtime Database** in the left menu
   - You'll see your database URL (e.g., `https://marketmate-xxxxx.firebaseio.com`)

2. **Navigate to the Data Tab**
   - Click on the **Data** tab
   - You should see the root of your database

3. **Create Admin Node**
   - Click the **+** icon next to the root node
   - For **Name**, enter: `admins`
   - For **Value**, leave empty for now
   - Click **Add**

4. **Add Your First Admin**
   - Click the **+** icon next to the `admins` node
   - For **Name**, Firebase will auto-generate an ID (or enter a custom ID like `admin_001`)
   - For **Value**, click the **+** icon to add child fields:

   ```
   admins
     └── -ABC123XYZ (auto-generated ID)
         ├── userId: "YOUR_USER_ID_HERE"
         ├── email: "admin@marketmate.com"
         ├── name: "System Administrator"
         ├── role: "super_admin"
         ├── permissions: ["verify_agents", "manage_users", "manage_requests", "view_analytics", "manage_payout", "system_settings", "view_logs", "send_notifications"]
         ├── isActive: true
         ├── createdAt: 1703289600000
         └── lastLoginAt: null
   ```

5. **Add Each Field Individually**
   - Click **+** next to the admin ID node
   - Add each field one by one:
     - **Name**: `userId`, **Value**: (your actual user ID from the `users` collection)
     - **Name**: `email`, **Value**: `"admin@marketmate.com"`
     - **Name**: `name`, **Value**: `"System Administrator"`
     - **Name**: `role`, **Value**: `"super_admin"`
     - **Name**: `isActive`, **Value**: `true` (boolean)
     - **Name**: `createdAt`, **Value**: `1703289600000` (number - current timestamp)
     - **Name**: `lastLoginAt`, **Value**: `null`
   
   - For **permissions** (array):
     - **Name**: `permissions`
     - Click the **+** icon next to `permissions`
     - Add array items with index 0, 1, 2, etc.:
       - `0`: `"verify_agents"`
       - `1`: `"manage_users"`
       - `2`: `"manage_requests"`
       - `3`: `"view_analytics"`
       - `4`: `"manage_payout"`
       - `5`: `"system_settings"`
       - `6`: `"view_logs"`
       - `7`: `"send_notifications"`

### Option B: Import JSON (Faster Method)

1. **Get Your User ID First**
   - In Firebase Console → Realtime Database → Data tab
   - Navigate to `users` node
   - Find your user account and copy the user ID (the key/node name)

2. **Prepare JSON Data**
   Create a file `admin_data.json` with this content (replace `YOUR_USER_ID` with actual ID):

   ```json
   {
     "admins": {
       "admin_001": {
         "userId": "YOUR_USER_ID",
         "email": "admin@marketmate.com",
         "name": "System Administrator",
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
         "createdAt": 1703289600000,
         "lastLoginAt": null
       }
     }
   }
   ```

3. **Import to Firebase**
   - In Realtime Database → Data tab
   - Click the **⋮** (three dots menu) at the top right
   - Select **Import JSON**
   - Choose your `admin_data.json` file
   - Click **Import**

---

## 📱 Step 2: Add Admin Access to the App

### Update the App to Show Admin Dashboard

You need to add a way to access the admin dashboard. Here are the options:

### Option 1: Add Admin Button to Profile Screen

Add this to your customer or agent profile screen:

```dart
// In customer_profile_screen.dart or agent_profile_screen.dart

// Add this import at the top
import '../admin/admin_dashboard_screen.dart';
import '../../data/service_locator.dart';

// Add this FutureBuilder in your build method
FutureBuilder<bool>(
  future: ServiceLocator().adminRepository.isAdmin(authState.user.userId),
  builder: (context, snapshot) {
    if (snapshot.data == true) {
      return ListTile(
        leading: const Icon(Icons.admin_panel_settings, color: AppColors.error),
        title: const Text('Admin Dashboard'),
        subtitle: const Text('Manage system'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AdminDashboardScreen(),
            ),
          );
        },
      );
    }
    return const SizedBox.shrink();
  },
),
```

### Option 2: Add Debug Menu Item

For testing, add this to your debug menu (if you have one):

```dart
ListTile(
  leading: const Icon(Icons.admin_panel_settings),
  title: const Text('Admin Dashboard'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminDashboardScreen(),
      ),
    );
  },
),
```

### Option 3: Create Admin Login Flow

For production, you might want a separate admin login:

1. Add admin login screen
2. Check if user is admin after authentication
3. Route to admin dashboard if true, else show error

---

## 🧪 Step 3: Test Admin Access

### 3.1 Verify Admin User Setup

1. **Check Firebase Database**
   - Go to Realtime Database → Data
   - Verify the `admins` node exists
   - Verify your admin entry has all required fields

2. **Run the App**
   ```bash
   flutter run
   ```

3. **Login with Admin Account**
   - Use the same email/password as your `userId` in the admin entry
   - The user must exist in both `users` and `admins` collections

4. **Access Admin Dashboard**
   - Look for the admin button/menu item you added
   - Click to navigate to the admin dashboard

### 3.2 Expected Dashboard Features

Once you access the admin dashboard, you should see:

✅ **Statistics Cards**
- Total Users
- Active Agents
- Pending Agents (with notification badge if > 0)
- Active Requests
- Completed Requests
- Total Revenue

✅ **Quick Actions Menu**
- Agent Verification (shows pending count)
- User Management
- Request Monitoring
- Analytics & Reports

✅ **System Overview**
- Request Completion Rate
- Agent Verification Rate
- Summary statistics

---

## 👥 Admin Roles & Permissions

### Super Admin (`super_admin`)
- Full access to all features
- Can manage other admins
- Has all permissions automatically

### Admin (`admin`)
- Verify agents
- Manage users
- Manage requests
- View analytics
- Manage payouts
- Send notifications
- View logs

### Moderator (`moderator`)
- Verify agents
- Manage requests
- View analytics

### Available Permissions

```dart
verify_agents       // Approve/reject agent applications
manage_users        // Suspend/unsuspend users
manage_requests     // Override request statuses
view_analytics      // Access analytics dashboard
manage_payout       // Handle agent payouts
system_settings     // Modify system configuration
view_logs           // Access admin action logs
send_notifications  // Broadcast notifications
```

---

## 🔍 Agent Verification Workflow

Once in the admin dashboard:

1. **Click "Agent Verification"**
   - Shows list of pending agent applications
   - Displays agent details, documents, bank info

2. **Review Agent Documents**
   - Selfie photo
   - NIN number
   - Bank account details
   - (Click "View Selfie" or "View NIN Document" to see uploads)

3. **Take Action**
   - **Approve**: Agent status → `approved`, can start working
   - **Reject**: Enter reason, agent status → `rejected`

4. **Actions are Logged**
   - All approvals/rejections tracked in `admin_logs`
   - Includes timestamp, admin ID, action, and details

---

## 📊 Database Structure

### Admin User Structure
```
admins/
  └── {adminId}
      ├── userId: string (matches users collection)
      ├── email: string
      ├── name: string
      ├── role: "super_admin" | "admin" | "moderator"
      ├── permissions: string[]
      ├── isActive: boolean
      ├── createdAt: timestamp
      └── lastLoginAt: timestamp
```

### Admin Logs Structure (Auto-created)
```
admin_logs/
  └── {logId}
      ├── adminId: string
      ├── action: string (e.g., "approve_agent", "reject_agent")
      ├── targetId: string (user/agent/request ID)
      ├── details: string
      └── timestamp: timestamp
```

---

## 🚨 Troubleshooting

### "No admin found" or Dashboard doesn't show

**Check:**
1. ✅ Admin entry exists in Firebase `admins` collection
2. ✅ `userId` in admin entry matches your logged-in user ID
3. ✅ `isActive` is set to `true`
4. ✅ User is logged in with correct account

**Fix:**
```dart
// Add debug logging to check admin status
final userId = authState.user.userId;
final isAdmin = await ServiceLocator().adminRepository.isAdmin(userId);
print('🔍 User ID: $userId');
print('🔍 Is Admin: $isAdmin');
```

### Statistics showing 0 or null

**This is normal if:**
- No users registered yet
- No agents verified yet
- No requests created yet

**Test with sample data:**
1. Create a few user accounts
2. Create an agent application
3. Create some delivery requests
4. Statistics will update automatically

### Agent verification not working

**Check:**
1. ✅ Agent exists in `agents` collection
2. ✅ Agent status is `pending`
3. ✅ Admin has `verify_agents` permission
4. ✅ Check console for error messages

---

## 🔒 Security Best Practices

1. **Use Strong Admin Credentials**
   - Use unique, strong passwords for admin accounts
   - Never share admin credentials

2. **Limit Admin Users**
   - Only create admin accounts for trusted personnel
   - Use `moderator` role for limited access

3. **Monitor Admin Logs**
   - Regularly review `admin_logs` for suspicious activity
   - Track who approved/rejected which agents

4. **Disable Inactive Admins**
   - Set `isActive: false` for admins who no longer need access
   - Don't delete admin entries (preserve audit trail)

5. **Production Security Rules**
   - Update Firebase security rules to restrict admin access
   - Example rule:
   ```json
   {
     "rules": {
       "admins": {
         ".read": "auth != null && root.child('admins').child(auth.uid).child('isActive').val() === true",
         ".write": false
       }
     }
   }
   ```

---

## 📝 Quick Reference

### Get Your User ID
```dart
// In app code
final userId = FirebaseAuth.instance.currentUser?.uid;
print('User ID: $userId');
```

Or from Firebase Console:
1. Realtime Database → Data
2. Navigate to `users` node
3. Find your user entry
4. Copy the node key (that's the user ID)

### Admin Navigation Route
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const AdminDashboardScreen(),
  ),
);
```

### Check Admin Permissions
```dart
final admin = await ServiceLocator().adminRepository.getAdminUser(userId);
if (admin != null && admin.hasPermission('verify_agents')) {
  // User can verify agents
}
```

---

## 🎯 Next Steps

After setting up admin access:

1. **Create First Admin** ✅
2. **Access Dashboard** ✅
3. **Verify Test Agent** (create agent application first)
4. **Review Statistics**
5. **Explore Other Features**:
   - User Management (suspend/unsuspend)
   - Request Monitoring
   - Analytics (coming soon)

---

## 💡 Tips

- **Test in Development First**: Set up admin access in your development environment before production
- **Use Different Accounts**: Test with separate customer, agent, and admin accounts
- **Monitor Logs**: Check Firebase console logs for errors
- **Hot Reload**: After updating admin permissions, you may need to restart the app

---

## 📞 Support

If you encounter issues:
1. Check Firebase Console for data structure
2. Review console logs for error messages
3. Verify user authentication
4. Ensure all required fields are present in admin entry

**Common Issues:**
- User ID mismatch → Double-check `userId` in admin entry
- Permissions not working → Verify `permissions` array format
- Dashboard not showing → Check `isActive` flag

---

**Last Updated:** December 23, 2025
**App Version:** MarketMate v1.0
**Firebase:** Realtime Database + Authentication
