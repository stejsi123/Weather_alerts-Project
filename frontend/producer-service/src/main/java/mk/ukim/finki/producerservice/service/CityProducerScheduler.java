package mk.ukim.finki.producerservice.service;


import mk.ukim.finki.producerservice.area.SkopjeAreaResolver;
import mk.ukim.finki.producerservice.client.MeasurementProducer;
import mk.ukim.finki.producerservice.config.PulseEcoProperties;
import mk.ukim.finki.producerservice.model.CityMeasurement;
import mk.ukim.finki.producerservice.pulseeco.PulseEcoClient;
import mk.ukim.finki.producerservice.pulseeco.RawDataView;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.web.client.HttpClientErrorException;

import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

@Component
public class CityProducerScheduler {

    private static final Logger log = LoggerFactory.getLogger(CityProducerScheduler.class);

    private final PulseEcoProperties properties;
    private final PulseEcoClient pulseEcoClient;
    private final MeasurementProducer measurementProducer;


    public CityProducerScheduler(PulseEcoProperties properties,
                             PulseEcoClient pulseEcoClient,
                             MeasurementProducer measurementProducer,
                             SkopjeAreaResolver skopjeAreaResolver) {
    this.properties = properties;
    this.pulseEcoClient = pulseEcoClient;
    this.measurementProducer = measurementProducer;
  
    }

   @Scheduled(fixedDelayString = "${producer.poll-interval-ms:60000}")
public void fetchForAllCities() {
    for (PulseEcoProperties.Account acc : properties.getAccounts()) {
        fetchForCity(acc.getCity());
    }
}


    private void fetchForCity(String city) {
        try {
            List<RawDataView> rawList = pulseEcoClient.getCurrentData(city);

            log.info("Fetched {} measurements for city {}", rawList.size(), city.toUpperCase());

            rawList.stream()
                    .map(raw -> toMeasurement(city, raw))
                    .forEach(measurement -> {

                        // Helpful log to verify area dividing works
                        log.info("Publish: city={} area={} pos={} metric={} value={}",
                                measurement.getCity(),
                                measurement.getArea(),
                                measurement.getPosition(),
                                measurement.getMetric(),
                                measurement.getValue());

                        measurementProducer.publishMeasurement(measurement);
                    });

        } catch (HttpClientErrorException e) {
            log.warn("Failed to fetch data for city {}: HTTP {} {}",
                    city.toUpperCase(), e.getStatusCode().value(), e.getStatusText());
        } catch (Exception e) {
            log.error("Unexpected error while fetching data for city {}", city.toUpperCase(), e);
        }
    }

    private CityMeasurement toMeasurement(String city, RawDataView raw) {
        // ---- timestamp ----
        Instant ts;
        try {
            OffsetDateTime odt = OffsetDateTime.parse(raw.getStamp(), DateTimeFormatter.ISO_OFFSET_DATE_TIME);
            ts = odt.toInstant();
        } catch (Exception e) {
            ts = Instant.now();
        }

        // ---- value ----
        double value;
        try {
            value = Double.parseDouble(raw.getValue());
        } catch (NumberFormatException ex) {
            value = Double.NaN;
        }

        // ---- resolve area ----
        // Skopje: municipality via polygon resolver
        // Other cities: use city name as area (prevents mixing under "unknown_area")
      // ---- resolve area (CITY-ONLY MODE) ----
String area = city.toLowerCase(); // skopje, veles, ohrid, bitola, tetovo, kumanovo


        // ---- build measurement ----
        return new CityMeasurement(
                city.toUpperCase(),
                area,
                raw.getSensorId(),
                raw.getPosition(),
                ts,
                raw.getType(),
                value
        );
    }
}
