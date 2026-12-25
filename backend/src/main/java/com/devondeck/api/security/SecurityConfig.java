package com.devondeck.api.security;

import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Map;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
public class SecurityConfig {
    @Bean
    FilterRegistrationBean<JwtAuthenticationFilter> jwtFilterServletRegistration(
            JwtAuthenticationFilter jwtAuthenticationFilter
    ) {
        FilterRegistrationBean<JwtAuthenticationFilter> registration =
                new FilterRegistrationBean<>(jwtAuthenticationFilter);
        registration.setEnabled(false);
        return registration;
    }

    @Bean
    SecurityFilterChain securityFilterChain(
            HttpSecurity http,
            JwtAuthenticationFilter jwtAuthenticationFilter,
            ObjectMapper objectMapper
    ) throws Exception {
        http
                .cors(Customizer.withDefaults())
                .csrf(csrf -> csrf.disable())
                .formLogin(form -> form.disable())
                .httpBasic(basic -> basic.disable())
                .logout(logout -> logout.disable())
                .sessionManagement(session ->
                        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS)
                )
                .exceptionHandling(exceptions -> exceptions
                        .authenticationEntryPoint((request, response, cause) -> {
                            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                            response.setContentType(MediaType.APPLICATION_JSON_VALUE);
                            objectMapper.writeValue(
                                    response.getOutputStream(),
                                    Map.of("message", "Authentification requise.")
                            );
                        })
                        .accessDeniedHandler((request, response, cause) -> {
                            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                            response.setContentType(MediaType.APPLICATION_JSON_VALUE);
                            objectMapper.writeValue(
                                    response.getOutputStream(),
                                    Map.of("message", "Rôle insuffisant.")
                            );
                        }))
                // US-04 à US-06 : les routes protégées exigent un rôle porté par le JWT.
                .authorizeHttpRequests(authorize -> authorize
                        .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                        .requestMatchers(
                                HttpMethod.POST,
                                "/api/developers/register",
                                "/api/developers/login",
                                "/api/organisations/register",
                                "/api/organisations/login"
                        ).permitAll()
                        .requestMatchers(HttpMethod.PUT, "/api/profiles/*/cv")
                        .hasRole("DEVELOPPEUR")
                        .requestMatchers(HttpMethod.DELETE, "/api/profiles/*/cv")
                        .hasRole("DEVELOPPEUR")
                        .requestMatchers(HttpMethod.GET, "/api/profiles/*/cv")
                        .hasAnyRole("ORGANISATION", "DEVELOPPEUR")
                        .requestMatchers(HttpMethod.POST, "/api/profiles")
                        .hasRole("DEVELOPPEUR")
                        .requestMatchers(HttpMethod.PUT, "/api/profiles/*")
                        .hasRole("DEVELOPPEUR")
                        .requestMatchers(
                                HttpMethod.PUT,
                                "/api/profiles/*/bio",
                                "/api/profiles/*/languages",
                                "/api/profiles/*/skills"
                        ).hasRole("DEVELOPPEUR")
                        .requestMatchers(HttpMethod.DELETE, "/api/profiles/*/skills/*")
                        .hasRole("DEVELOPPEUR")
                        .requestMatchers("/api/profiles/**").permitAll()
                        .requestMatchers("/api/developer/**", "/api/developers/me/**")
                        .hasRole("DEVELOPPEUR")
                        .requestMatchers("/api/organisation/**").hasRole("ORGANISATION")
                        .requestMatchers("/api/organization/**").hasRole("ORGANISATION")
                        .requestMatchers(HttpMethod.GET, "/api/developers").hasRole("ORGANISATION")
                        .requestMatchers("/api/developers/me").hasRole("DEVELOPPEUR")
                        .requestMatchers(HttpMethod.POST, "/api/messages").hasRole("ORGANISATION")
                        .requestMatchers(HttpMethod.GET, "/api/messages/received")
                        .hasRole("DEVELOPPEUR")
                        .requestMatchers(HttpMethod.PUT, "/api/messages/*/read")
                        .hasRole("DEVELOPPEUR")
                        .requestMatchers("/api/notifications/**").hasRole("DEVELOPPEUR")
                        .requestMatchers(HttpMethod.POST, "/api/auth/logout")
                        .hasAnyRole("ORGANISATION", "DEVELOPPEUR")
                        .anyRequest().authenticated()
                )
                .addFilterBefore(
                        jwtAuthenticationFilter,
                        UsernamePasswordAuthenticationFilter.class
                );

        return http.build();
    }
}
