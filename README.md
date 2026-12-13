# Humumar Delivery Partner App

Flutter companion app for Humumar Delivery Partners, built with the **Hyperlocal Pulse** design system to match the Humumar Customer & Merchant Apps.

## Implemented Screens
1. **Login** (`/login`) — Curved crimson header with yellow `HUMUMAR` branding and `DELIVERY PARTNER` badge, delivery scooter illustration, `+91` mobile input, password visibility toggle, `Remember me`, OTP-based `Forgot password?`, full-width Crimson `Login` button with loading state, `Continue with OTP`, and `Create Account` link (no bottom nav on login).
2. **Create Account** (`/register`) — 3-step onboarding (`01 Personal`, `02 Vehicle`, `03 Documents`) with profile photo upload, mobile OTP verification, vehicle dropdown (`Motorcycle`, `Scooter`, `Bicycle`, `Electric Scooter`), 5 document upload cards (Camera/Gallery picker, upload progress, preview dialog, and Green/Amber/Red status badges), Terms & Privacy consent checkbox, and submission confirmation dialog.
3. **Delivery Partner Profile** (`/profile`) — Crimson header with notification bell & settings icon, rider identity & stats card (`₹4,250` Earnings, `142` Deliveries, `4.8` Rating, interactive `Online` / `Offline` toggle, `Verified Partner` badge), grouped cards (`Personal Information`, `Vehicle Information`, `Bank & Payment Details`, `Documents & Verification`, `Account Settings`, `Help & Support`), confirmation `Logout` dialog, and 4-tab bottom navigation (`Home`, `Orders`, `Earnings`, `Profile`).

## Running in VS Code
1. Go to **File → Open Folder...** and select the root `humumar_delivery_app` folder (do not open individual subfolders).
2. Click **Trust** if VS Code asks to trust the folder (to exit Restricted Mode).
3. In the terminal run `flutter pub get`, pick a target device (Chrome or Android Emulator), and press **F5** (or run `flutter run -d chrome`).
