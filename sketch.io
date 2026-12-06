#include <WiFi.h>
#include <PubSubClient.h>
#include <DHTesp.h>

// ---------------- WIFI SETTINGS ----------------

const char* ssid = "Wokwi-GUEST";
const char* password = "";

// ---------------- MQTT SETTINGS ----------------

const char* mqtt_server = "broker.hivemq.com";
const int mqtt_port = 1883;

const char* topic_data = "esp32/wokwi/device01/data";
const char* topic_cmd  = "esp32/wokwi/device01/cmd";

// ---------------- PIN CONFIGURATION ----------------

const int DHT_PIN = 15;
const int LED_PIN = 23;

const float TEMP_THRESHOLD = 30.0;

// ---------------- OBJECTS ----------------

WiFiClient espClient;
PubSubClient client(espClient);
DHTesp dhtSensor;

// ---------------- VARIABLES ----------------

unsigned long lastMsg = 0;
const long interval = 5000;

// ---------------- MQTT CALLBACK ----------------

void callback(char* topic, byte* payload, unsigned int length) {

  String message = "";

  for (unsigned int i = 0; i < length; i++) {
    message += (char)payload[i];
  }

  Serial.print("Received message: ");
  Serial.println(message);

  if (String(topic) == topic_cmd) {

    if (message == "ON") {
      digitalWrite(LED_PIN, HIGH);
      Serial.println("LED turned ON");
    }

    else if (message == "OFF") {
      digitalWrite(LED_PIN, LOW);
      Serial.println("LED turned OFF");
    }
  }
}

// ---------------- WIFI CONNECTION ----------------

void connectWiFi() {

  Serial.print("Connecting to WiFi");

  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password, 6);

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.println();
  Serial.println("WiFi Connected!");

  Serial.print("IP Address: ");
  Serial.println(WiFi.localIP());
}

// ---------------- MQTT CONNECTION ----------------

void reconnectMQTT() {

  while (!client.connected()) {

    Serial.print("Connecting to MQTT...");

    String clientId = "ESP32_Wokwi_Device01";

    if (client.connect(clientId.c_str())) {

      Serial.println("Connected!");

      client.subscribe(topic_cmd);

      Serial.println("Subscribed to command topic");

    }

    else {

      Serial.print("Failed, state = ");
      Serial.println(client.state());

      delay(3000);
    }
  }
}

// ---------------- SETUP ----------------

void setup() {

  Serial.begin(115200);

  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);

  // Initialize DHT22
  dhtSensor.setup(DHT_PIN, DHTesp::DHT22);

  // Connect WiFi
  connectWiFi();

  // Configure MQTT
  client.setServer(mqtt_server, mqtt_port);
  client.setCallback(callback);

  Serial.println("Smart Monitoring System Started!");

}

// ---------------- MAIN LOOP ----------------

void loop() {

  // Check WiFi connection
  if (WiFi.status() != WL_CONNECTED) {
    connectWiFi();
  }

  // Check MQTT connection
  if (!client.connected()) {
    reconnectMQTT();
  }

  client.loop();

  // Read sensor every 5 seconds
  if (millis() - lastMsg >= interval) {

    lastMsg = millis();

    TempAndHumidity data =
      dhtSensor.getTempAndHumidity();

    float temperature = data.temperature;
    float humidity = data.humidity;

    // Check sensor readings
    if (isnan(temperature) || isnan(humidity)) {

      Serial.println("DHT22 Sensor Error!");
      return;
    }

    // Display readings
    Serial.println("------------------------");

    Serial.print("Temperature: ");
    Serial.print(temperature);
    Serial.println(" °C");

    Serial.print("Humidity: ");
    Serial.print(humidity);
    Serial.println(" %");

    // Automatic LED alert
    if (temperature >= TEMP_THRESHOLD) {

      digitalWrite(LED_PIN, HIGH);
      Serial.println("ALERT: High Temperature!");

    }

    else {

      digitalWrite(LED_PIN, LOW);
      Serial.println("Temperature Normal");

    }

    // Create JSON data
    char json[100];

    snprintf(json, sizeof(json),
      "{\"temperature\":%.2f,\"humidity\":%.2f}",
      temperature, humidity);

    // Publish sensor data
    if (client.publish(topic_data, json)) {

      Serial.print("Published: ");
      Serial.println(json);

    }

    else {

      Serial.println("MQTT Publish Failed!");

    }

    Serial.println("------------------------");
  }
}
