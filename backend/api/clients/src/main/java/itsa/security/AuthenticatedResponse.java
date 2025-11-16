package itsa.security;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;
import java.util.List;

public class AuthenticatedResponse {
    private String message;
    private UserData userdata;

    public String getMessage() {
        return message;
    }

    public UserData getData() {
        return userdata;
    }

    public class UserData {
        private String id;  // user id
        private String username;
        private List<String> groups;  // user roles
        private Attributes attributes;

        public String getId() {
            return id;
        }

        public String getUsername() {
            return username;
        }

        public List<String> getGroups() {
            return groups;
        }

        public Attributes getAttributes() {
            return attributes;
        }
    }

    @JsonIgnoreProperties(ignoreUnknown = true)
    public class Attributes {
        private String email;

        public String getEmail() {
            return email;
        }

        @JsonProperty("email")
        public void setEmail(String email) {
            this.email = email;
        }
    }
    
}
