# ESP32-IoT-Monitoring-System
Real-time ESP32-based temperature and humidity monitoring system using MQTT, DHT22, and a web dashboard with live charts, automatic temperature alerts, and remote LED control.
# ESP32-Based IoT Temperature and Humidity Monitoring System

## Project Overview

This project is an IoT-based environmental monitoring system using ESP32 and a DHT22 sensor. It collects temperature and humidity readings and transmits the data to a web-based dashboard using MQTT communication.

The dashboard displays live sensor readings, visualizes data through charts, provides temperature alerts, and allows remote LED control.

## Features

- Real-time temperature monitoring
- Real-time humidity monitoring
- MQTT-based wireless communication
- Live web dashboard with charts
- Automatic high-temperature detection
- LED alert when temperature exceeds 30°C
- Remote LED ON/OFF control through the dashboard

## Technologies Used

- ESP32
- DHT22 Temperature and Humidity Sensor
- MQTT Protocol
- HiveMQ Public MQTT Broker
- HTML, CSS and JavaScript
- MQTT.js
- Chart.js
- Wokwi Simulator
- Visual Studio Code

## Hardware Connections

| Component | ESP32 Connection |
|---|---|
| DHT22 VCC | 3.3V |
| DHT22 DATA | GPIO 15 |
| DHT22 GND | GND |
| LED Anode | GPIO 23 through 220Ω resistor |
| LED Cathode | GND |

## System Architecture

DHT22 Sensor → ESP32 → MQTT Broker → Web Dashboard

The dashboard can also publish commands through MQTT to control the ESP32 LED.

## MQTT Topics

- Sensor data: `esp32/wokwi/device01/data`
- LED commands: `esp32/wokwi/device01/cmd`

## Temperature Alert Logic

- Temperature below 30°C: Normal condition, LED OFF.
- Temperature at or above 30°C: High-temperature alert, LED ON.

## Project Testing

The system was tested under two simulated temperature conditions:

| Temperature | Expected Result |
|---|---|
| 24°C | Normal alert, LED OFF |
| 35°C | High-temperature alert, LED ON |

Both test cases were successful.

## How to Run

1. Open the ESP32 circuit in Wokwi.
2. Start the simulation.
3. Open the dashboard folder in Visual Studio Code.
4. Launch `index.html` using Live Server.
5. Observe the live sensor readings and test LED controls.

## Future Improvements

- Store historical sensor readings in a database.
- Add user authentication.
- Deploy the dashboard online.
- Add additional environmental sensors.
- Use a private MQTT broker for a more secure deployment.

## Note

This project uses a public MQTT broker for educational simulation and testing. The public broker is shared, so it should not be used for sensitive data or production deployments.
<img width="1915" height="1012" alt="Screenshot 2026-12-06 194036" src="https://github.com/user-attachments/assets/aed0a8ac-87ee-46bd-a5ed-8f6c8c64f784" />
