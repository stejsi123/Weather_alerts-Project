package mk.ukim.finki.producerservice.pulseeco;

import mk.ukim.finki.producerservice.config.PulseEcoProperties;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.List;

@Service
public class PulseEcoClientImpl implements PulseEcoClient {

    private static final Logger log = LoggerFactory.getLogger(PulseEcoClientImpl.class);

    private final RestTemplate restTemplate;
    private final PulseEcoProperties props;

    public PulseEcoClientImpl(RestTemplate restTemplate, PulseEcoProperties props) {
        this.restTemplate = restTemplate;
        this.props = props;
    }

    private String baseUrl(String cityName) {
        String c = cityName == null ? "" : cityName.trim().toLowerCase();
        return "https://" + c + ".pulse.eco/rest";
    }

    @Override
    public List<RawDataView> getCurrentData(String cityName) {
        String cityTrimmed = cityName == null ? "" : cityName.trim();
        String url = baseUrl(cityTrimmed) + "/current";

        var acc = props.accountFor(cityTrimmed);

        // DEBUG (safe): helps you prove if whitespace exists
        log.debug("PulseEco auth selected: city='{}' username='{}' (passLen={}) url={}",
                acc.getCity(),
                acc.getUsername(),
                acc.getPassword() == null ? -1 : acc.getPassword().length(),
                url
        );

        HttpHeaders headers = new HttpHeaders();
        headers.setBasicAuth(acc.getUsername(), acc.getPassword(), StandardCharsets.UTF_8);

        HttpEntity<Void> entity = new HttpEntity<>(headers);

        ResponseEntity<RawDataView[]> resp =
                restTemplate.exchange(url, HttpMethod.GET, entity, RawDataView[].class);

        RawDataView[] body = resp.getBody();
        return body == null ? List.of() : Arrays.asList(body);
    }
}
