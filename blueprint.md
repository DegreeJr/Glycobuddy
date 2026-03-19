# Glycobuddy - Blueprint

## Overview

Glycobuddy is an AI and gamification-based mobile app designed to help children manage their diet and physical activities to prevent early diabetes. The app uses Firebase for its backend and the Hugging Face API for its AI features.

## Design System & UI/UX Guidelines

*   **Primary Color:** `#40BF4D` (Medium Green) - Evokes health, vitality, and growth.
*   **Background Color:** `#E8F8E9` (Light Green) - Clean, calm, and spacious canvas.
*   **Accent Color:** `#66E6CC` (Turquoise-Cyan) - Highlights key information and interactive elements.
*   **Typography:** 'PT Sans' - Main font for all text, ensuring readability with a warm, modern feel.
*   **Visual Style:** Illustrative and playful icons with consistent stroke weights and soft rounded edges.
*   **Layout:** Clean, spacious, mobile-first, with prominent placement of key interactive elements for gamification.
*   **Animations:** Subtle and delightful animations for positive feedback (e.g., coin collection, quest completion).

## Core Features

1.  **AI Food Scanner:**
    *   Scan food to get AI-generated results: estimated sugar content, a "Sugar Score" (%), visual warnings, and substitution suggestions.
2.  **Gamification (Quests & Leaderboard):**
    *   Daily streak system.
    *   Quests to earn coins (e.g., "Scan 3 makanan hari ini").
    *   Leaderboard for competition.
3.  **Virtual Pet & Evolution Tree:**
    *   An engaging virtual pet that evolves based on the user's habits.
4.  **AI Risk Assessment:**
    *   A quiz to assess the user's lifestyle and calculate their diabetes risk.

## Firestore NoSQL Schema

### Users Collection

*   **Collection:** `users`
*   **Document ID:** `userId`
*   **Data:**
    ```json
    {
      "username": "String",
      "email": "String",
      "createdAt": "Timestamp",
      "coins": "Number",
      "streak": "Number",
      "lastQuestCompletion": "Timestamp",
      "riskAssessmentScore": "Number"
    }
    ```

### Quests Collection

*   **Collection:** `quests`
*   **Document ID:** `questId`
*   **Data:**
    ```json
    {
      "title": "String",
      "description": "String",
      "coinReward": "Number",
      "type": "String" // e.g., 'scan', 'drink_water', 'no_packaged_drinks'
    }
    ```

### Leaderboard Collection

*   **Collection:** `leaderboard`
*   **Document ID:** `userId`
*   **Data:**
    ```json
    {
      "username": "String",
      "score": "Number", // Based on quests, streaks, etc.
      "userId": "String" // Foreign key to users collection
    }
    ```

### Virtual Pet States Collection

*   **Collection:** `virtualPets`
*   **Document ID:** `userId`
*   **Data:**
    ```json
    {
      "userId": "String", // Foreign key to users collection
      "name": "String",
      "level": "Number",
      "evolutionStage": "String", // e.g., 'egg', 'baby', 'adult_form_1'
      "health": "Number", // 0-100
      "experience": "Number"
    }
    ```

## Current Task: Initial Project Setup

1.  **Add Dependencies:** Add `google_fonts`, `http`, `provider`, and `image_picker` to `pubspec.yaml`.
2.  **Create Theme:** Implement the app's theme in `lib/theme/app_theme.dart`.
3.  **Create Hugging Face Service:** Implement the service in `lib/services/hugging_face_service.dart`.
4.  **Create Food Scanner Screen:** Implement the UI in `lib/screens/food_scanner_screen.dart`.
5.  **Update `main.dart`:** Integrate the theme and set the home screen.
