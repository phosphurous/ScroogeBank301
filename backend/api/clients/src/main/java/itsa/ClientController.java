package itsa;

import java.util.concurrent.atomic.AtomicLong;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.beans.factory.annotation.Autowired;

import java.util.List;


@RestController
public class ClientController {

	@Autowired
	private ClientService countryService = new ClientService();
	
	@RequestMapping("/")
    public String getHello() {
        return "Hello, World!";
    }
	
	@RequestMapping("/api/clients")
    public List<Client> get_all_clients() {
        return countryService.getAllClients();
    }

    @RequestMapping("/api/clients/{clientId}")
    public Client get_client(@PathVariable String clientId) {
        return countryService.getClient(clientId);
    }
	
}
