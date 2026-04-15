# Zen 

Zen is an interactive mobile application developed for Android devices that allows users to seamlessly search, listen to, and download music. Downloaded music is saved directly to the device's local storage, ensuring that users can listen to their music even without an active internet connection. 

---

## 📱 Features

### **User Authentication**
- Secure registration and login system  
- Passwords hashed using SHA256  
- Offline mode available for accessing locally downloaded songs  

### **Music Search & Playback**
- Search songs by title via home screen search bar  
- Built-in audio player with:
  - Play / pause
  - Next / previous track
  - Scrubber for seeking
- Background playback support with lock screen and notification controls  

### **Offline Downloading**
- Download any song to local device storage  
- Play downloaded songs without internet connection  

### **Smart Recommendations**
- Automatically queues related tracks after playback  
- Recommendations based on the currently playing song  

### **Library & Playlists**
- Auto-generated libraries:
  - Local files
  - Favorite songs
- Create, edit, and delete custom playlists  
- Import/export playlists using JSON format  

### **Settings & Customization**
- Dark / Light mode toggle  
- Offline mode switch (disable online features)  
- Multi-language support:
  - English
  - German
  - French
  - Spanish  

---

## 🖼️ Screenshots

### Login & Registration
<p align="center">
  <img width="194" src="https://github.com/user-attachments/assets/71d541ff-1f6d-4ed8-a181-5ddceb956a22" />
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img width="194" src="https://github.com/user-attachments/assets/7e0f5370-bc28-4e83-ae68-d34146f9795d" />
</p>

---

### Music Search & Player
<p align="center">
  <img width="194" src="https://github.com/user-attachments/assets/8e7c15a0-775d-4129-be57-114324c20d39" />
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img width="194" height="417" src="https://github.com/user-attachments/assets/d58f28e6-0bde-4edb-a9bd-62d8b8cc902c" />
</p>

---

### Library & Playlist
<p align="center">
  <img width="194" src="https://github.com/user-attachments/assets/b3cbb58d-8cf8-4f77-8e8e-8cf6c5f1b118" />
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img width="194" src="https://github.com/user-attachments/assets/c9529168-c408-4b09-95cd-b51d2de8cb2e" />
</p>

---

### Settings & Language
<p align="center">
  <img width="194" src="https://github.com/user-attachments/assets/ac7c6a4c-fba1-416d-becb-0e5908f77785" />
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img width="194" src="https://github.com/user-attachments/assets/974e80ae-c3fb-4716-8646-53bac233dfff" />
</p>

---

## 🛠️ Technologies Used

**Flutter**
- Primary framework for building the cross-platform UI
- Handles app structure, state management, and user interactions
- Ensures smooth performance on Android devices

**Firebase (Firestore & Storage)**
- **Firestore**: NoSQL database for storing:
  - User credentials
  - Account details
  - Custom playlists
- **Firebase Storage**:
  - Stores downloaded songs
  - Enables fast offline access without repeated API calls

**YouTube Data API**
- Powers the search functionality
- Retrieves:
  - Video titles
  - Thumbnails
  - Video IDs
- Used as the main content discovery source

**RapidAPI**
- Converts YouTube video IDs into downloadable audio sources
- Returns direct MP3 download links in JSON format

**Spotify API**
- Used for recommendation engine
- Provides related track suggestions based on currently playing song
- Improves playlist continuity and discovery
