package mk.ukim.finki.aggregatorservice.model;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Getter
@Setter
@NoArgsConstructor
public class ReadingMessage {

    private String city;
    private String area;
    private String sensorId;
    private String position;
    private Instant timestamp;
    private String metric;
    private double value;
}
