package mk.ukim.finki.aggregatorservice.model;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Getter
@Setter
@NoArgsConstructor
public class MetricMessage {
    private String area;       // city (skopje, ohrid...)
    private String metric;     // pm10, pm25, temperature...
    private double value;      // average value
    private Instant timestamp; // when it was calculated
}
