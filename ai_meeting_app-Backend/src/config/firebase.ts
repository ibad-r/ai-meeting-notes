import { cert, getApps, initializeApp } from "firebase-admin/app";
import serviceAccount from "../../firebase-service-account.json" with { type: "json" };

if (getApps().length === 0) {
  initializeApp({
    credential: cert(serviceAccount as any),
  });
}