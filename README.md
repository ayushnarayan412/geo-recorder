# Geo-Tagged Video Recording App

A Flutter-based mobile application that records videos along with **real-time GPS location tracking** and replays them with the **exact recorded route displayed on a map**.  
The app works **offline-first**, storing videos and their geo-metadata locally, and provides a synchronized video + map playback experience.

---

## Features

-  Video recording using device camera  
- Real-time GPS tracking during recording  
- Captures latitude, longitude, speed, heading, and timestamps  
- Live path visualization on Google Maps  
- Video playback synced with recorded route  
- Gallery with video thumbnails  
- Offline local storage using Hive  
- Camera switching & flash control  
- Clean MVC architecture  

---

## 🛠️ Tech Stack

- **Language:** Dart  
- **Framework:** Flutter  
- **State Management:** GetX  
- **Local Database:** Hive  
- **Maps:** Google Maps Flutter SDK  
- **Location:** Geolocator  
- **Camera & Media:**  
  - camera  
  - video_player  
  - video_thumbnail  
- **Architecture:** MVC (Model–View–Controller)

---

##  App Flow

1. User records a video  
2. App continuously captures GPS points during recording  
3. Video + full location path are saved locally  
4. Gallery displays recorded videos instantly  
5. Playback shows:
   - Video player with controls  
   - Map highlighting the exact route taken during recording  

---

## 🧠 How It Works

- **CameraServiceController** handles video recording  
- **LocationController** streams GPS updates  
- **MapController** visualizes live and playback routes  
- **GalleryController** manages stored videos  
- **PlaybackController** synchronizes video timeline with GPS path  

Each recorded video stores a list of timestamped location points, allowing accurate geo-replay even when viewed later or offline.
