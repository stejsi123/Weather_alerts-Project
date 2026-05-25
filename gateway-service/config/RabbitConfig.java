package mk.ukim.finki.gatewayservice.config;

import org.springframework.amqp.core.Binding;
import org.springframework.amqp.core.BindingBuilder;
import org.springframework.amqp.core.Queue;
import org.springframework.amqp.core.TopicExchange;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitConfig {

    public static final String METRICS_EXCHANGE = "metrics.exchange";
    public static final String ALERTS_EXCHANGE  = "alerts.exchange";

    public static final String METRICS_QUEUE = "gw.metrics";
    public static final String ALERTS_QUEUE  = "gw.alerts";

    @Bean
    public TopicExchange metricsExchange() {
        return new TopicExchange(METRICS_EXCHANGE);
    }

    @Bean
    public TopicExchange alertsExchange() {
        return new TopicExchange(ALERTS_EXCHANGE);
    }

    @Bean
    public Queue metricsQueue() {
        return new Queue(METRICS_QUEUE, true);
    }

    @Bean
    public Queue alertsQueue() {
        return new Queue(ALERTS_QUEUE, true);
    }

    @Bean
    public Binding metricsBinding(Queue metricsQueue, TopicExchange metricsExchange) {
        return BindingBuilder.bind(metricsQueue)
                .to(metricsExchange)
                .with("metrics.city.#");
    }

    @Bean
    public Binding alertsBinding(Queue alertsQueue, TopicExchange alertsExchange) {
        return BindingBuilder.bind(alertsQueue)
                .to(alertsExchange)
                .with("alerts.city.#");
    }
}
