# Payment App + Midtrans Sandbox

Flutter wallet application with Midtrans Snap (top up) and IRIS (withdraw) integration, backed by a lightweight Node.js API for local development.

## Requirements

- Flutter 3.8.0+ (Dart 3.8)
- Node.js 18+
- Midtrans sandbox account with Snap credentials (and IRIS keys when disbursement is enabled)

## Backend (Node.js)

The backend lives in `backend/` and exposes the endpoints consumed by the Flutter app.

1. Install dependencies:

   ```bash
   cd backend
   npm install
   ```

2. Copy environment variables and fill your sandbox keys (values from the prompt are already scaffolded):

   ```bash
   cp .env.example .env
   # Edit .env and make sure MIDTRANS_* keys are correct.
   # Fill IRIS_CLIENT_KEY / IRIS_CLIENT_SECRET once IRIS is activated.
   ```

3. Run the server:

   ```bash
   npm run dev
   ```

   The API listens on `http://localhost:3000` and exposes routes under `/api/v1/...`. When running the Flutter Android emulator, the app will call `http://10.0.2.2:3000/api/v1`.

### Midtrans configuration checklist

- **Snap / Core API**: No additional configuration is needed beyond having the sandbox keys.
- **Payment notification URL**: point Midtrans to your local webhook endpoint (use a tunnel such as ngrok):

  ```
  https://<your-ngrok-domain>/api/v1/midtrans/notification
  ```

  Set the same URL in the Midtrans dashboard (Settings → Configuration → Payment Notification URL).
- **IRIS (Disbursement)**: request activation from Midtrans. Once the dashboard shows IRIS keys, place them in `.env` and restart the backend. Without IRIS keys the withdraw endpoint will store requests locally and keep them pending.

## Flutter app

1. Fetch dependencies:

   ```bash
   flutter pub get
   ```

2. Run the application (use the Android emulator or iOS simulator):

   ```bash
   flutter run
   ```

### Flow overview

- **Top up saldo**
  - User enters nominal on the Top Up page.
  - App asks backend for a Midtrans Snap transaction and opens it inside an in-app WebView.
  - After payment succeeds (or whenever the WebView closes) the app polls `/api/v1/payment/status/:orderId` to refresh saldo.
- **Tarik saldo**
  - User selects sumber saldo, mengisi nominal, dan mendata rekening bank.
  - Backend requests an IRIS payout (or keeps the request pending until IRIS is configured) and immediately updates the local wallet summary so the UI reflects the deduction.

### Configuration tips

- The default base URL (`http://10.0.2.2:3000/api/v1`) works for Android emulator. For physical devices, change `_baseUrl` in `lib/services/api_service.dart` to point to your LAN IP.
- When testing webhooks locally, keep the backend running and expose it through a tunnel so Midtrans can reach it.

## Folder snapshot

- `backend/` – Express server integrating with Midtrans Snap & IRIS.
- `lib/services/api_service.dart` – HTTP client with Midtrans-specific helpers.
- `lib/providers/saldo_provider.dart` – Business logic for saldo, top up, and withdraw flows.
- `lib/pages/topup_page.dart` & `lib/pages/midtrans_payment_page.dart` – Snap payment UI.
- `lib/pages/tariksaldo_page.dart` – Withdraw UI with bank account form.

## Testing the flows

1. Login with any email/password combination (the demo backend auto-registers).
2. Top up a small amount (e.g., Rp 10.000) and complete the sandbox payment.
3. Confirm webhook delivery updates saldo (check console logs or riwayat transaksi).
4. Request a withdraw—without IRIS keys the status will remain “PENDING”, with keys it will follow the IRIS payout lifecycle.

Happy coding! 🎯
