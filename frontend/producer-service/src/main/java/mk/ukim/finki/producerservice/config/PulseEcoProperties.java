package mk.ukim.finki.producerservice.config;

import jakarta.annotation.PostConstruct;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
@ConfigurationProperties(prefix = "pulseeco")
public class PulseEcoProperties {

    private List<Account> accounts;

    public static class Account {
        private String city;
        private String username;
        private String password;

        public String getCity() { return city; }
        public void setCity(String city) { this.city = trimOrNull(city); }

        public String getUsername() { return username; }
        public void setUsername(String username) { this.username = trimOrNull(username); }

        public String getPassword() { return password; }
        public void setPassword(String password) { this.password = trimOrNull(password); }

        private static String trimOrNull(String s) {
            return s == null ? null : s.trim();
        }
    }

    public List<Account> getAccounts() { return accounts; }
    public void setAccounts(List<Account> accounts) { this.accounts = accounts; }

    public Account accountFor(String city) {
        String wanted = city == null ? null : city.trim();

        if (accounts == null || accounts.isEmpty()) {
            throw new IllegalStateException("pulseeco.accounts is not configured (empty/null)");
        }

        return accounts.stream()
                .filter(a -> a.getCity() != null && a.getCity().equalsIgnoreCase(wanted))
                .findFirst()
                .orElseThrow(() -> new IllegalArgumentException("No PulseEco account configured for city: " + city));
    }

    @PostConstruct
    public void validate() {
        if (accounts == null || accounts.isEmpty()) {
            throw new IllegalStateException("pulseeco.accounts is not configured (empty/null)");
        }
    }
}
