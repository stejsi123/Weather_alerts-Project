package mk.ukim.finki.gatewayservice.listener;

import mk.ukim.finki.gatewayservice.model.AlertMessage;
import mk.ukim.finki.gatewayservice.model.MetricMessage;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Component;


public class RabbitStreamsListener {

    private static final Logger log = LoggerFactory.getLogger(RabbitStreamsListener.class);
    private final SimpMessagingTemplate messagingTemplate;

    public RabbitStreamsListener(SimpMessagingTemplate messagingTemplate) {
        this.messagingTemplate = messagingTemplate;
    }

    @RabbitListener(
            queues = "gw.alerts",
            containerFactory = "rabbitListenerContainerFactory"
    )
    public void onAlert(AlertMessage alert) {
        String city = (alert.getArea() == null ? "unknown" : alert.getArea()).toLowerCase();
        messagingTemplate.convertAndSend("/topic/alerts/" + city, alert);
        log.info("[GATEWAY] Alert -> /topic/alerts/{} level={}", city, alert.getLevel());
    }

    @RabbitListener(
            queues = "gw.metrics",
            containerFactory = "rabbitListenerContainerFactory"
    )
    public void onMetric(MetricMessage metric) {
        String city = (metric.getArea() == null ? "unknown" : metric.getArea()).toLowerCase();
        messagingTemplate.convertAndSend("/topic/metrics/" + city, metric);
        log.info("[GATEWAY] Metric -> /topic/metrics/{} {}={}", city, metric.getMetric(), metric.getValue());
    }
}
