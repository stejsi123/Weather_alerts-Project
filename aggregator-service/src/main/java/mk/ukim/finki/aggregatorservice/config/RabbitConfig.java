package mk.ukim.finki.aggregatorservice.config;

import org.springframework.amqp.core.Binding;
import org.springframework.amqp.core.BindingBuilder;
import org.springframework.amqp.core.Queue;
import org.springframework.amqp.core.TopicExchange;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitConfig {

    public static final String READINGS_EXCHANGE = "readings.exchange";
    public static final String METRICS_EXCHANGE  = "metrics.exchange";
    public static final String ALERTS_EXCHANGE   = "alerts.exchange";

    // ✅ THIS MUST MATCH WHAT RABBITMQ SHOWS
    public static final String AGG_QUEUE = "agg.readings";

    @Bean
    public TopicExchange readingsExchange() {
        return new TopicExchange(READINGS_EXCHANGE);
    }

    @Bean
    public TopicExchange metricsExchange() {
        return new TopicExchange(METRICS_EXCHANGE);
    }

    @Bean
    public TopicExchange alertsExchange() {
        return new TopicExchange(ALERTS_EXCHANGE);
    }

    @Bean
    public Queue aggReadingsQueue() {
        return new Queue(AGG_QUEUE, true);
    }

    @Bean
    public Binding aggReadingsBinding() {
        return BindingBuilder
                .bind(aggReadingsQueue())
                .to(readingsExchange())
                .with("reading.#"); // VERY IMPORTANT
    }
}
