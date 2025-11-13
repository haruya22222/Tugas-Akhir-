#include <SPI.h>
#include <LoRa.h>
#include <Wire.h>
#include <Adafruit_Sensor.h>
#include <Adafruit_ADXL345_U.h>
#include <math.h>

// LoRa Shield
#define SS    10
#define RST   9
#define DIO0  2
#define BAND  433E6

// Anemometer
#define ANEMO_PIN  3
volatile unsigned int anemoCount = 0;

// Kalibrasi
const float kalibrasiAnemo = 0.0516; // faktor kalibrasi anemometer
unsigned long previousMillis = 0;
const long interval = 1000; // 1 detik

// Inisialisasi ADXL345
Adafruit_ADXL345_Unified accel = Adafruit_ADXL345_Unified(12345);

// Counter data
unsigned int counter = 1;

// Interrupt anemometer
void countAnemo() {
  anemoCount++;
}

void setup() {
  Serial.begin(9600);

  // === Anemometer ===
  pinMode(ANEMO_PIN, INPUT_PULLUP);
  attachInterrupt(digitalPinToInterrupt(ANEMO_PIN), countAnemo, RISING);

  // === LoRa ===
  LoRa.setPins(SS, RST, DIO0);
  if (!LoRa.begin(BAND)) {
    Serial.println("LoRa gagal!");
    while (1);
  }
  Serial.println("LoRa TX siap");

  // === ADXL345 ===
  if (!accel.begin()) {
    Serial.println("ADXL345 tidak terdeteksi!");
    while (1);
  }
  accel.setRange(ADXL345_RANGE_2_G); // ±2g untuk sensitifitas tinggi
  Serial.println("ADXL345 siap");
}

void loop() {
  unsigned long currentMillis = millis();
  if (currentMillis - previousMillis >= interval) {
    previousMillis = currentMillis;

    // Baca kecepatan angin
    float kecepatanAngin = anemoCount * kalibrasiAnemo;

    // Baca ADXL345 (X, Y, Z)
    sensors_event_t event;
    accel.getEvent(&event);

    float ax = event.acceleration.x; // m/s^2
    float ay = event.acceleration.y;
    float az = event.acceleration.z;

    // Hitung sudut kemiringan
    float roll  = atan2(ay, az) * 180.0 / PI;
    float pitch = atan2(-ax, sqrt(ay * ay + az * az)) * 180.0 / PI;

    // Buat payload data
    String data = String(counter) + ", " +           // counter ditambahkan
                  String(kecepatanAngin, 2) + ", " +
                  String(ax, 2) + ", " +
                  String(ay, 2) + ", " +
                  String(az, 2) + ", " +
                  String(roll, 2) + ", " +
                  String(pitch, 2);

    Serial.println(data);

    // Kirim via LoRa
    LoRa.beginPacket();
    LoRa.print(data);
    LoRa.endPacket();

    // Reset counter anemometer
    anemoCount = 0;

    // Update counter (1 - 1000)
    counter++;
    if (counter > 1000) {
      counter = 1;
    }
  }
}
