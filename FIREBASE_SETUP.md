# Firebase Database Rules Setup

## How to Deploy Database Rules

### Option 1: Using Firebase Console (Recommended for Quick Setup)

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Navigate to **Realtime Database** → **Rules** tab
4. Copy the contents of `database.rules.json` from this project
5. Paste into the Rules editor
6. Click **Publish**

### Option 2: Using Firebase CLI

1. Install Firebase CLI if not already installed:
   ```bash
   npm install -g firebase-tools
   ```

2. Login to Firebase:
   ```bash
   firebase login
   ```

3. Initialize Firebase in your project (if not done):
   ```bash
   firebase init database
   ```
   - Select your Firebase project
   - Accept the default database rules file or specify `database.rules.json`

4. Deploy the rules:
   ```bash
   firebase deploy --only database
   ```

## Database Indexes Included

The rules file includes the following indexes for optimal query performance:

### users
- `email`, `role`, `createdAt`

### requests
- `customerId`, `assignedAgentId`, `status`, `createdAt`

### payments
- `customerId`, `agentId`, `requestId`, `status`, `createdAt`

### ratings
- `customerId`, `agentId`, `taskId`, `createdAt`

### agent_locations
- `isAvailable`, `updatedAt`

## Security Rules

- Authentication is required for all read/write operations
- Users can read/write their own data
- Admins have elevated permissions
- Agents can update their own location data

## Additional Security Rules Files

The project includes security rules for all Firebase services:

### Firestore Rules (`firestore.rules`)
- Chat access control (participants only)
- Message permissions
- Notifications (user-specific)
- User settings

### Storage Rules (`storage.rules`)
- Profile photos (5MB limit, images only)
- Agent documents (10MB limit, images/PDFs)
- Chat images (authenticated users)
- Payment proofs (authenticated users)
- File size and type validation

To deploy Firestore and Storage rules:
```bash
firebase deploy --only firestore:rules
firebase deploy --only storage:rules
```

Or deploy all rules at once:
```bash
firebase deploy --only database,firestore:rules,storage:rules
```

## Troubleshooting

If you see errors like:
```
Index not defined, add ".indexOn": "customerId", for path "/ratings"
```

This means the database rules haven't been deployed yet. Follow the steps above to deploy them.

### Permission Denied Errors

If you get "permission denied" errors:
1. Check that you're authenticated (`request.auth != null`)
2. Verify your user role in the database
3. Ensure rules are deployed: `firebase deploy --only database,firestore:rules,storage:rules`
4. Check Firebase Console → Rules tab for syntax errors
