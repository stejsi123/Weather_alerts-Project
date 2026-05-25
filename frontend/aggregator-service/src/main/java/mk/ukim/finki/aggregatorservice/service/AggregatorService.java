package mk.ukim.finki.aggregatorservice.service;

import mk.ukim.finki.aggregatorservice.config.RabbitConfig;
import mk.ukim.finki.aggregatorservice.model.AlertMessage;
import mk.ukim.finki.aggregatorservice.model.MetricMessage;
import mk.ukim.finki.aggregatorservice.model.ReadingMessage;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.HashMap;
import java.util.Map;

/**
 * Business logic: aggregates readings and publishes:
 *  1) METRICS stream (always) -> metrics.city.<area>
 *  2) ALERTS stream (only on level change) -> alerts.city.<area>
 *
 * Listener is in ReadingListener.java.
 */
@Service
public class AggregatorService {

    private final RabbitTemplate rabbitTemplate;

    // Window per (area|metric), last N values
    private final Map<String, Deque<Double>> windows = new HashMap<>();
    private static final int WINDOW_SIZE = 10;

    // Track last alert level so we only publish when it changes
    private final Map<String, String> lastLevelByKey = new HashMap<>();

    public AggregatorService(RabbitTemplate rabbitTemplate) {
        this.rabbitTemplate = rabbitTemplate;
    }

    public void process(String area, String metric, ReadingMessage reading) {
        if (area == null || area.isBlank()) area = "unknown";
        if (metric == null || metric.isBlank()) metric = "unknown";

        area = area.toLowerCase();   // keep city-only lowercase
        metric = metric.toLowerCase();

        String key = area + "|" + metric;

        Deque<Double> window = windows.computeIfAbsent(key, k -> new ArrayDeque<>());
        window.addLast(reading.getValue());
        while (window.size() > WINDOW_SIZE) window.removeFirst();

        double avg = window.stream().mapToDouble(Double::doubleValue).average().orElse(0.0);

        // =========================================================
        // ✅ (1) METRICS STREAM (always) -> for Flutter live UI
        // routing key: metrics.city.<area>  e.g. metrics.city.skopje
        // =========================================================
        MetricMessage metricMsg = new MetricMessage();
        metricMsg.setArea(area);
        metricMsg.setMetric(metric);
        metricMsg.setValue(avg);
        metricMsg.setTimestamp(Instant.now());

        String metricsRoutingKey = "metrics.city." + area;
        rabbitTemplate.convertAndSend(RabbitConfig.METRICS_EXCHANGE, metricsRoutingKey, metricMsg);

        // =========================================================
        // ✅ (2) ALERT STREAM (only on state change) -> for Firebase + UI banner
        // routing key: alerts.city.<area>  e.g. alerts.city.skopje
        // =========================================================

        String level;
        double threshold;

        if ("pm10".equalsIgnoreCase(metric)) {
            threshold = 50.0;
            level = (avg > threshold) ? "RED" : "GREEN";
        } else if ("pm25".equalsIgnoreCase(metric)) {
            threshold = 25.0; // example (you can adjust)
            level = (avg > threshold) ? "RED" : "GREEN";
        } else {
            // for non-air metrics, no alert (keep GREEN)
            threshold = 0.0;
            level = "GREEN";
        }

        String last = lastLevelByKey.get(key);

        // publish only when state changes
        if (last == null || !last.equals(level)) {
            lastLevelByKey.put(key, level);

            AlertMessage alert = new AlertMessage();
            alert.setArea(area);
            alert.setMetric(metric);
            alert.setLevel(level);
            alert.setValue(avg);
            alert.setThreshold(threshold);
            alert.setTimestamp(Instant.now());
            alert.setReason("Avg " + metric + " over last " + window.size() + " readings = " + avg);

            String alertRoutingKey = "alerts.city." + area;
            rabbitTemplate.convertAndSend(RabbitConfig.ALERTS_EXCHANGE, alertRoutingKey, alert);

            System.out.println("[AGGREGATOR] ALERT: rk=" + alertRoutingKey + " level=" + level + " avg=" + avg);
        } else {
            System.out.println("[AGGREGATOR] No alert change: area=" + area + " metric=" + metric + " level=" + level + " avg=" + avg);
        }

        System.out.println("[AGGREGATOR] METRIC: rk=" + metricsRoutingKey + " avg=" + avg);
    }
}
