package itsa.messaging;

import java.util.Map;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestTemplate;

@Component
public class LoggingStatusClient {

    private final RestTemplate http = new RestTemplate();

    @Value("${logging.service.url:http://logging:8080}")
    private String loggingBaseUrl;

    public Map<String, Object> getCommunicationStatus(String id) throws RestClientException {
        String url = String.format("%s/communications/%s/status", loggingBaseUrl, id);
        ResponseEntity<Map> resp = http.getForEntity(url, Map.class);
        return resp.getBody();
    }
}
