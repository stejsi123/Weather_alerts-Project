package mk.ukim.finki.producerservice.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class SensorView {

    
    private String sensorId;

    
    private String position;

    
    private String comments;

    
    private String type;

    
    private String description;

    
    private String status;
}
