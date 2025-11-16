package itsa.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.core.env.Environment;
import org.springframework.http.*;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.client.HttpStatusCodeException;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

@Component
public class AuthFilter extends OncePerRequestFilter {
    private final RestTemplate restTemplate;
    private final String authenticatedUrl;

    public AuthFilter(RestTemplate restTemplate, Environment env) {
        this.restTemplate = restTemplate;
        // get the api gateway endpoint from application.properties
        String apiGatewayEndpoint = env.getProperty("api.gateway.endpoint");
        if (apiGatewayEndpoint == null || apiGatewayEndpoint.isBlank()) {
            throw new IllegalStateException("api.gateway.endpoint is not configured");
        }
        // make url api-gateway-url/api/users/authenticated
        this.authenticatedUrl = apiGatewayEndpoint + "/api/users/authenticated";
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain) throws ServletException, IOException {
        String authHeader = request.getHeader(HttpHeaders.AUTHORIZATION);
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            response.setStatus(HttpStatus.UNAUTHORIZED.value());
            return;
        }

        try {
            HttpHeaders headers = new HttpHeaders();
            headers.set(HttpHeaders.AUTHORIZATION, authHeader);
            HttpEntity<Void> entity = new HttpEntity<>(headers);
            ResponseEntity<AuthenticatedResponse> resp = restTemplate.exchange(authenticatedUrl, HttpMethod.GET, entity, AuthenticatedResponse.class);

            AuthenticatedResponse body = resp.getBody();  // get the response body
            if (body == null || body.getData() == null) {
                System.out.println("Failed to get JSON body");
                response.setStatus(HttpStatus.UNAUTHORIZED.value());
                return;
            }

            String userId = body.getData().getId();  // user id
            List<String> groups = body.getData().getGroups();  // user roles

            // forbid a user if they have admin role
            boolean isAdmin = groups != null && groups.contains("admin");
            boolean isSuperadmin = groups != null && groups.contains("superadmin");
            if (isAdmin || isSuperadmin) {
                response.setStatus(HttpStatus.FORBIDDEN.value());
                return;
            }

            if (!resp.getStatusCode().is2xxSuccessful()) {
                response.setStatus(HttpStatus.UNAUTHORIZED.value());
                return;
            }

            List<SimpleGrantedAuthority> authorities = groups.stream()
                .map(org.springframework.security.core.authority.SimpleGrantedAuthority::new)
                .toList();

            UsernamePasswordAuthenticationToken authentication =
                new UsernamePasswordAuthenticationToken(userId, null, authorities);

            SecurityContextHolder.getContext().setAuthentication(authentication);
            filterChain.doFilter(request, response);
        } catch(HttpStatusCodeException e) {
            response.setStatus(HttpStatus.UNAUTHORIZED.value());
        } catch (Exception e) {
            response.setStatus(HttpStatus.UNAUTHORIZED.value());
        }
    }
}
