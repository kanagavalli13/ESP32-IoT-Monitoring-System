
// 1. MQTT broker connection
const brokerUrl = "wss://broker.hivemq.com:8884/mqtt";

const client = mqtt.connect(brokerUrl, {
    clientId: "web_dashboard_" + Math.random().toString(16).substring(2, 10),
    clean: true,
    connectTimeout: 10000,
    reconnectPeriod: 3000
});

// 2. MQTT topics (must match your ESP32 code)
const topicData = "esp32/wokwi/device01/data";
const topicCommand = "esp32/wokwi/device01/cmd";

// 3. Get HTML elements
const temperatureDisplay = document.getElementById("temperature");
const humidityDisplay = document.getElementById("humidity");
const connectionStatus = document.getElementById("connection-status");
const alertMessage = document.getElementById("alert-message");
const lastUpdated = document.getElementById("last-updated");

// 4. Connect to MQTT broker
client.on("connect", function () {
    console.log("Connected to MQTT broker!");

    connectionStatus.textContent = "Connected";
    connectionStatus.style.color = "#22c55e";

    // Subscribe to sensor data
    client.subscribe(topicData, function (error) {
        if (error) {
            console.error("Subscription failed:", error);
        } else {
            console.log("Subscribed to:", topicData);
        }
    });
});

// 5. Handle connection errors
client.on("error", function (error) {
    console.error("MQTT error:", error);
    connectionStatus.textContent = "Connection error";
    connectionStatus.style.color = "#ef4444";
});

client.on("offline", function () {
    connectionStatus.textContent = "Offline";
    connectionStatus.style.color = "#ef4444";
});

// 6. Receive ESP32 sensor data
client.on("message", function (topic, message) {

    if (topic === topicData) {
        try {
            const data = JSON.parse(message.toString());

            const temperature = Number(data.temperature);
            const humidity = Number(data.humidity);

            if (!Number.isFinite(temperature) || !Number.isFinite(humidity)) {
                throw new Error("Invalid sensor values");
            }

            // Update dashboard readings
            temperatureDisplay.textContent = temperature.toFixed(2) + " °C";
            humidityDisplay.textContent = humidity.toFixed(2) + " %";

            // Temperature alert
            if (temperature >= 30) {
                alertMessage.textContent = "⚠ High Temperature Detected!";
                alertMessage.style.color = "#ef4444";
            } else {
                alertMessage.textContent = "Temperature is Normal";
                alertMessage.style.color = "#22c55e";
            }

            // Last updated time
            lastUpdated.textContent =
                "Last updated: " + new Date().toLocaleTimeString();

            // Update chart
            updateChart(temperature, humidity);

        } catch (error) {
            console.error("Invalid sensor message:", error);
        }
    }
});

// 7. Send LED commands to ESP32
document.getElementById("led-on").addEventListener("click", function () {
    client.publish(topicCommand, "ON");
    console.log("LED ON command sent");
});

document.getElementById("led-off").addEventListener("click", function () {
    client.publish(topicCommand, "OFF");
    console.log("LED OFF command sent");
});

// 8. Create live chart
const chartContext = document.getElementById("sensorChart").getContext("2d");

const sensorChart = new Chart(chartContext, {
    type: "line",
    data: {
        labels: [],
        datasets: [
            {
                label: "Temperature (°C)",
                data: [],
                borderColor: "#38bdf8",
                tension: 0.3
            },
            {
                label: "Humidity (%)",
                data: [],
                borderColor: "#22c55e",
                tension: 0.3
            }
        ]
    },
    options: {
        responsive: true,
        animation: false,
        scales: {
            y: {
                beginAtZero: true
            }
        }
    }
});

// 9. Update chart with new readings
function updateChart(temperature, humidity) {

    const time = new Date().toLocaleTimeString();

    sensorChart.data.labels.push(time);
    sensorChart.data.datasets[0].data.push(temperature);
    sensorChart.data.datasets[1].data.push(humidity);

    // Keep only the latest 10 readings
    if (sensorChart.data.labels.length > 10) {
        sensorChart.data.labels.shift();
        sensorChart.data.datasets.forEach(dataset => {
            dataset.data.shift();
        });
    }

    sensorChart.update();
}

