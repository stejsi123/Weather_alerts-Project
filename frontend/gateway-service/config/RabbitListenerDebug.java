package mk.ukim.finki.gatewayservice.config;

import org.springframework.amqp.rabbit.listener.RabbitListenerEndpointRegistry;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitListenerDebug {

    @Bean
    public CommandLineRunner rabbitListenerStartupLog(RabbitListenerEndpointRegistry registry) {
        return args -> {
            System.out.println("=== Rabbit Listener Containers ===");
            registry.getListenerContainerIds().forEach(id ->
                    System.out.println("Listener container id: " + id)
            );
            System.out.println("=================================");
        };
    }
}
