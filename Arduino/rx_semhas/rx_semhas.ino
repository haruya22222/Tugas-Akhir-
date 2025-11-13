#include <SPI.h>
#include <LoRa.h>
#include <WiFi.h>
#include <Firebase_ESP_Client.h>
#include "addons/TokenHelper.h"
#include "addons/RTDBHelper.h"
#include <TimeLib.h>
#include <NTPClient.h>
#include <HTTPClient.h>

// LoRa
#define SS 18
#define RST 23
#define DI0 26
#define BAND 433E6

// WiFi
#define WIFI_SSID "nisaz"
#define WIFI_PASSWORD "11223388"

// Firebase
#define API_KEY "AIzaSyCNxXd60uyItje_kHKMBer_jK_NzFD5voY"
#define FIREBASE_PROJECT_ID "sistemmonitoringgelombang"
#define USER_EMAIL "yaaharu311@gmail.com"
#define USER_PASSWORD "kenapabisabegitu"

FirebaseData fbdo;
FirebaseAuth auth;
FirebaseConfig config;

// NTP
#define NTP_SERVER "time.nist.gov"
WiFiUDP ntpUDP;
NTPClient timeClient(ntpUDP, NTP_SERVER);

// Variabel untuk mencegah notifikasi berulang
String kondisiSebelumnya = "";

// Fungsi Waktu
String getTanggalWaktu() {
  timeClient.update();
  unsigned long rawTime = timeClient.getEpochTime();
  time_t t = rawTime + (7 * 3600);
  char buffer[20];
  sprintf(buffer, "%02d/%02d/%04d %02d:%02d:%02d", day(t), month(t), year(t), hour(t), minute(t), second(t));
  return String(buffer);
}

String getFormattedTime() {
  timeClient.update();
  unsigned long rawTime = timeClient.getEpochTime();
  time_t t = rawTime + (7 * 3600);
  int jam = hour(t), menit = minute(t), detik = second(t);
  unsigned long ms = millis() % 1000;
  char buffer[20];
  sprintf(buffer, "%02d:%02d:%02d.%03lu", jam, menit, detik, ms);
  return String(buffer);
}

// Decision Tree
String klasifikasiGelombang(float angin, float arus) {
  if (arus <= 0.10) {
    if (angin <= 5.66) {
      return "Aman";
    } else if (angin <= 8.53) {
      return "Waspada";
    } else {
      return "Waspada";
    }
  } else {
    if (angin <= 8.05) {
      if (arus <= 1.00) {
        return "Waspada";
      } else {
        return "Waspada";
      }
    } else {
      if (arus <= 1.00) {
        return "Waspada";
      } else {
        return "Bahaya";
      }
    }
  }
}

// Kirim Notifikasi
void sendNotificationToServer(const char *title, const char *body, const char *topic)
{
  if (WiFi.status() == WL_CONNECTED)
  {
    HTTPClient http;
    http.begin("http://172.20.10.3:3000/data"); // GANTI dengan IP/URL server kamu
    http.addHeader("Content-Type", "application/json");

    String payload = "{";
    payload += "\"title\":\"" + String(title) + "\",";
    payload += "\"body\":\"" + String(body) + "\",";
    payload += "\"topic\":\"" + String(topic) + "\"";
    payload += "}";

    int httpResponseCode = http.POST(payload);

    Serial.print("Notif POST status: ");
    Serial.println(httpResponseCode);

    if (httpResponseCode > 0) {
      String response = http.getString();
      Serial.println("Response:");
      Serial.println(response);
    } else {
      Serial.println("Error on sending POST: " + http.errorToString(httpResponseCode));
    }

    http.end();
  }
  else
  {
    Serial.println("WiFi disconnected, can't send notification.");
  }
}

void setup() {
  Serial.begin(9600);

  // WiFi
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  while (WiFi.status() != WL_CONNECTED) delay(500);

  // NTP
  timeClient.begin();
  while (timeClient.getEpochTime() < 100000) {
    timeClient.update();
    delay(500);
  }

  // Firebase
  config.api_key = API_KEY;
  auth.user.email = USER_EMAIL;
  auth.user.password = USER_PASSWORD;
  config.token_status_callback = tokenStatusCallback;
  Firebase.begin(&config, &auth);
  Firebase.reconnectWiFi(true);
  Firebase.FCM.setServerKey("7e4b69612ac5d6addcbbf6812e23d65e4f5983c4");

  // LoRa
  SPI.begin(5, 19, 27, SS);
  LoRa.setPins(SS, RST, DI0);
  if (!LoRa.begin(BAND)) {
    Serial.println("LoRa gagal");
    while (1);
  }

  Serial.println("Receiver siap");
}

void loop() {
  int packetSize = LoRa.parsePacket();
  if (packetSize) {
    String receivedText = "";
    while (LoRa.available()) {
      receivedText += (char)LoRa.read();
    }

    if (receivedText.startsWith("TIME:")) return;

    int rssi = LoRa.packetRssi();
    String waktuTerima = getFormattedTime();

    int timeEnd = receivedText.indexOf(", ");
    int arusStart = timeEnd + 2;
    int arusEnd = receivedText.indexOf(", ", arusStart);
    int anginStart = arusEnd + 2;

    String waktuKirim = receivedText.substring(0, timeEnd);
    float arus = receivedText.substring(arusStart, arusEnd).toFloat();
    float angin = receivedText.substring(anginStart).toFloat();

    String kondisi = klasifikasiGelombang(angin, arus);
    Serial.print(arus, 2); Serial.print(", ");
    Serial.print(angin, 2); Serial.print(", ");
    Serial.print(kondisi); Serial.print(", ");
    Serial.print(rssi); Serial.println(" dBm");

    // Firestore Format
    String tanggalWaktu = getTanggalWaktu();
    String documentPath = "wavex/" + tanggalWaktu.substring(6, 10) + "-" + tanggalWaktu.substring(3, 5) + "-" + tanggalWaktu.substring(0, 2);
    String timestamp = "ts_" + String(timeClient.getEpochTime());

    FirebaseJson content;
    FirebaseJson nestedData;
    nestedData.set("Angin/doubleValue", angin);
    nestedData.set("Arus/doubleValue", arus);
    nestedData.set("Kondisi/stringValue", kondisi);
    content.set("fields/" + timestamp + "/mapValue/fields", nestedData);

    if (Firebase.Firestore.patchDocument(&fbdo, FIREBASE_PROJECT_ID, "", documentPath.c_str(), content.raw(), timestamp)) {
      Serial.println("Data terkirim ke Firestore");
    } else {
      Serial.println("Gagal kirim: " + fbdo.errorReason());
    }

    // Kirim Notifikasi hanya jika kondisi berubah
    if (kondisi != kondisiSebelumnya) {
      if (kondisi == "Bahaya") {
        sendNotificationToServer("Kondisi Gelombang Laut Bahaya", "Gelombang laut tinggi terdeteksi!", "ta_ews_annisa");
      } else if (kondisi == "Waspada") {
        sendNotificationToServer("Kondisi Gelombang Laut Waspada", "Kurangi Aktivitas di Pantai!", "ta_ews_annisa");
      } else if (kondisi == "Aman") {
        sendNotificationToServer("Kondisi Gelombang Laut Aman", "Aman untuk beraktivitas di Pantai!", "ta_ews_annisa");
      }
      kondisiSebelumnya = kondisi;
    }
  }
}
