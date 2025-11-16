package com.example.transactions.security;

import org.springframework.context.annotation.Bean;
import org.springframework.core.env.Environment;
import org.springframework.core.convert.converter.Converter;
import org.springframework.security.authentication.AbstractAuthenticationToken;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.oauth2.core.*;
import org.springframework.security.oauth2.jwt.*;
import org.springframework.security.oauth2.server.resource.authentication.*;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;
import java.util.*;
import java.util.stream.Collectors;

@Configuration
public class SecurityConfig {

    @Bean
    SecurityFilterChain security(HttpSecurity http, JwtDecoder jwtDecoder) throws Exception {
        http
            .cors(Customizer.withDefaults())
            .csrf(csrf -> csrf.disable())
            .sessionManagement(sm -> sm.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/actuator/health", "/unauthenticated/**").permitAll()
                .anyRequest().authenticated()
            )
            .oauth2ResourceServer(oauth -> oauth
                .jwt(jwt -> jwt
                    .decoder(jwtDecoder)
                    .jwtAuthenticationConverter(jwtAuthConverter())
                )
            );
        return http.build();
    }

    @Bean
    Converter<Jwt, ? extends AbstractAuthenticationToken> jwtAuthConverter() {
        return jwt -> {
            List<GrantedAuthority> authorities = new ArrayList<>();
            authorities.addAll(new JwtGrantedAuthoritiesConverter().convert(jwt));

            List<String> groups = jwt.getClaimAsStringList("cognito:groups");
            if (groups != null) {
                authorities.addAll(groups.stream()
                .map(g -> new SimpleGrantedAuthority("ROLE_" + g))
                .collect(Collectors.toList()));
            }

            String principal = Optional.ofNullable(jwt.getClaimAsString("username")).orElse(jwt.getSubject());
            return new JwtAuthenticationToken(jwt, authorities, principal);
        };
    }

    @Bean
    JwtDecoder jwtDecoder(Environment env) {
        boolean mockJwt = env.getProperty("app.security.mock-jwt", Boolean.class, false);

        if (mockJwt) {
            // MOCK MODE: accept any token string and fabricate a Jwt
            return token -> {
                Map<String, Object> claims = new HashMap<>();
                claims.put("sub", "mock-user-id");
                claims.put("username", "mock-user");
                claims.put("cognito:groups", List.of("Admin")); // so you get ROLE_Admin from your converter

                var now = java.time.Instant.now();

                return Jwt.withTokenValue(token != null ? token : "mock-token")
                        .header("alg", "none")
                        .issuedAt(now)
                        .expiresAt(now.plusSeconds(3600))
                        .claims(c -> c.putAll(claims))
                        .build();
            };
        }
        
        String issuer = env.getProperty("spring.security.oauth2.resourceserver.jwt.issuer-uri");
        // String jwks = env.getProperty("spring.security.oauth2.resourceserver.jwt.jwk-set-uri");
        String expectedAudience = env.getProperty("app.auth.expected-audience");

        NimbusJwtDecoder decoder = JwtDecoders.fromIssuerLocation(issuer);

        OAuth2TokenValidator<Jwt> base = JwtValidators.createDefaultWithIssuer(issuer);
        OAuth2TokenValidator<Jwt> timestamp = new JwtTimestampValidator(Duration.ofSeconds(60));

        OAuth2TokenValidator<Jwt> audience = jwt -> {
        List<String> aud = Optional.ofNullable(jwt.getAudience()).orElse(List.of());
        String clientId = jwt.getClaimAsString("client_id"); // present on Cognito access tokens
        boolean ok = aud.contains(expectedAudience) || expectedAudience.equals(clientId);
        return ok
            ? OAuth2TokenValidatorResult.success()
            : OAuth2TokenValidatorResult.failure(new OAuth2Error("invalid_token", "required audience/client_id not present", null));
        };

        OAuth2TokenValidator<Jwt> tokenUse = jwt -> {
        String use = jwt.getClaimAsString("token_use"); // "access" for access token
        return "access".equals(use)
            ? OAuth2TokenValidatorResult.success()
            : OAuth2TokenValidatorResult.failure(new OAuth2Error("invalid_token", "token_use must be 'access'", null));
        };

        decoder.setJwtValidator(new DelegatingOAuth2TokenValidator<>(base, timestamp, audience, tokenUse));
        return decoder;
    }
}
