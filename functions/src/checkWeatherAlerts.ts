import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import axios from "axios";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();
const messaging = admin.messaging();

export const checkWeatherAlerts = functions.pubsub
  .schedule("every 2 hours")
  .onRun(async (context) => {
    const apiKey = process.env.OWM_API_KEY;
    if (!apiKey) {
      console.error("OWM_API_KEY is not set in secrets");
      return null;
    }

    try {
      const usersSnap = await db.collection("users").get();
      for (const userDoc of usersSnap.docs) {
        const uid = userDoc.id;
        const locationsSnap = await db
          .collection("users")
          .doc(uid)
          .collection("locations")
          .get();

        if (locationsSnap.empty) continue;

        const tokensSnap = await db
          .collection("users")
          .doc(uid)
          .collection("fcmTokens")
          .get();

        if (tokensSnap.empty) continue;
        const fcmTokens = tokensSnap.docs.map((d) => d.id);

        for (const locDoc of locationsSnap.docs) {
          const locData = locDoc.data();
          const { lat, lon, name } = locData;

          const url = `https://api.openweathermap.org/data/3.0/onecall?lat=${lat}&lon=${lon}&units=metric&appid=${apiKey}`;
          const res = await axios.get(url);
          const data = res.data;

          const current = data.current;
          const alerts = data.alerts;

          let shouldAlert = false;
          const alertTitle = `Peringatan Cuaca: ${name}`;
          let alertBody = "";

          if (alerts && alerts.length > 0) {
            shouldAlert = true;
            alertBody = alerts[0].description || "Peringatan cuaca dari pemerintah.";
          } else if (current && current.weather && current.weather[0]) {
            const condition = (current.weather[0].main as String).toLowerCase();
            if (condition.includes("thunderstorm") || condition.includes("rain")) {
              shouldAlert = true;
              alertBody = `Kondisi saat ini: ${current.weather[0].description}. Harap siapkan payung.`;
            } else if (current.temp > 38) {
              shouldAlert = true;
              alertBody = `Suhu sangat tinggi (${current.temp}°C). Tetap terhidrasi.`;
            }
          }

          if (shouldAlert && fcmTokens.length > 0) {
            await messaging.sendEachForMulticast({
              tokens: fcmTokens,
              notification: {
                title: alertTitle,
                body: alertBody,
              },
            });
          }
        }
      }
    } catch (err) {
      console.error("Error running checkWeatherAlerts:", err);
    }
    return null;
  });
