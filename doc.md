# Turbasen - App Documentation

Turbasen is a hiking app for discovering and checking in at Norwegian hiking destinations. Users can explore destinations on a map, check in when they visit, compete on leaderboards, connect with friends, and complete challenges.

---

## Getting Started

### Signing In

When you open the app for the first time, you'll see the login screen. You can sign in with:

- **Google** (available on all devices)
- **Apple** (available on iPhone/iPad)

After signing in, you're taken to the map screen.

---

## The Map

The map is the main screen of the app. It shows all hiking destinations as markers on an interactive map.

- **Green markers** are destinations you've already visited.
- **Grey markers** are destinations you haven't visited yet.

The map centers on your current location when the app opens. Your position is shown as a pulsing blue dot.

### Tapping a Marker

When you tap a destination marker, a popup appears showing:

- A photo of the destination
- The destination name (tap to see full details)
- The elevation
- How far you are from it
- A "View Details" button

### Challenges Button

In the bottom-right corner of the map, there's a trophy button. If there are active challenges, a number badge shows how many. Tapping it opens the challenges list (see the Challenges section below).

---

## Destination Details

When you tap on a destination name or "View Details", you see the full destination page with:

- A large photo
- The name, elevation, and exact coordinates
- Your distance from the destination
- Tags describing the hike (e.g. difficulty level, scenery type like Mountain, Lake, Forest)
- A description of the hike
- Three tabs: **Latest**, **Leaderboard**, and **Mine**

### Latest Tab

Shows recent check-ins from your friends at this destination. If none of your friends have visited, it will say "No check-ins from friends yet."

### Leaderboard Tab

A ranked list of everyone who has checked in at this destination, sorted by number of visits. The top 3 are highlighted in green. Tap on any person to see all their check-ins at this destination.

### Mine Tab

Shows all of your own check-ins at this destination, with photos and dates.

---

## Checking In

To check in at a destination, you need to be **within 100 meters** of it.

- When you're close enough, the check-in button turns green and says "Check In".
- When you're too far away, the button is grey and says "Too far away".

### How to Check In

1. Get within 100 meters of the destination.
2. Tap the green "Check In" button.
3. Optionally take a photo with your camera or choose one from your gallery.
4. Tap "Check In" to confirm.

You can only check in once per destination per day. Your check-in appears in the leaderboard and in your friends' feeds.

---

## Challenges

Challenges are time-limited goals set by the app administrators. You can view active challenges by tapping the trophy button on the map.

### Challenge Types

**Count-based challenges**: You need to check in a certain number of times within a time window. For example, "Check in 5 times within 7 days" during the month of April.

**Destination-specific challenges**: You need to visit a specific destination within the challenge period. For example, "Hike Trolltunga before April 30th". You can tap the destination name to fly to its location on the map.

### Viewing Challenges

1. Tap the trophy button on the map.
2. You'll see a list of all active challenges with their type and date range.
3. Tap a challenge to see its full details, including the description and requirements.

---

## Social Features

The Social tab lets you connect with friends and see their activity.

### Friends Feed

The main Social screen shows a feed of recent check-ins from all your friends. This is a great way to see where your friends have been hiking.

### Finding Friends

1. Go to Social and tap the search icon.
2. Type a friend's name in the search field.
3. Results appear as you type.
4. Tap "Add Friend" to send a friend request.
5. The button changes to "Pending" while waiting for them to accept.

### Friend Requests

When someone sends you a friend request, you'll see a badge on the Social screen. Tap the requests icon to see pending requests. For each request, you can:

- Tap the green checkmark to accept
- Tap the red X to decline

### Friends List

View all your friends by tapping the friends icon. You can remove a friend by tapping the red icon next to their name and confirming.

---

## Profile

The Profile tab shows your account information:

- Your profile photo and name
- Your email address
- Your total number of check-ins
- A sign-out button

If you're an administrator, you'll also see an "Admin" button that takes you to the admin panel.

---

## Admin Panel

The admin panel is only accessible to administrators. It has two tabs: **Destinations** and **Challenges**.

### Managing Destinations

Administrators can add, edit, and delete hiking destinations.

**Adding a destination:**

1. Tap the + button on the Destinations tab.
2. Select a photo for the destination.
3. Enter the name and description.
4. Set the coordinates by entering them manually or by tapping "Select on Map" to pick a location visually.
5. Enter the elevation (this is automatically filled in when you select a location on the map).
6. Add tags to describe the hike — type a tag (e.g. "Mountain", "Easy", "Lake", "Family-friendly") and tap the + button. You can add multiple tags and remove them by tapping the X on each tag.
7. Tap "Create" or the checkmark to save.

**Editing a destination:** Tap on it in the list, or use the menu to select "Edit".

**Deleting a destination:** Use the menu next to the destination and select "Delete". You'll be asked to confirm.

### Managing Challenges

Administrators can create, edit, and delete challenges.

**Adding a challenge:**

1. Tap the + button on the Challenges tab.
2. Enter a name and description.
3. Choose the challenge type:
   - **Count-based**: Set the number of required check-ins and the time window (in days).
   - **Destination-specific**: Select the target destination from the dropdown.
4. Set the start and end dates.
5. Tap "Create" or the checkmark to save.

Challenges in the list show a status badge:
- **Green "Active"** — the challenge is currently running
- **Orange "Upcoming"** — the challenge hasn't started yet
- **Grey "Expired"** — the challenge has ended

---

## Technical Details

### Offline Support

The app caches data locally on your device. This means:

- The app loads faster on repeat visits since it doesn't need to re-download everything.
- Some features may work with limited connectivity, though an internet connection is needed for check-ins and real-time updates.

### Leaderboard Updates

Leaderboards update instantly when you check in. A weekly background process also runs to make sure all leaderboard data stays accurate.

### Location Permissions

The app needs access to your location to:

- Show your position on the map
- Calculate your distance to destinations
- Determine if you're close enough to check in

You'll be asked for location permission when you first open the app. The app works best with "While Using the App" permission enabled.

### Data & Privacy

- Your check-in photos are stored securely in the cloud.
- Only your friends can see your check-ins in the "Latest" tab.
- The leaderboard shows your name and visit count to all users.
- Your email is visible to users who search for you in the friend finder.
