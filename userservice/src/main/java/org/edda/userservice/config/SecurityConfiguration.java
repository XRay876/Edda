// package org.edda.userservice.config;

// import org.springframework.beans.factory.annotation.Value;
// import org.springframework.context.annotation.Bean;
// import org.springframework.context.annotation.Configuration;
// import org.springframework.http.HttpMethod;
// import org.springframework.security.authentication.AuthenticationManager;
// import org.springframework.security.authentication.ProviderManager;
// import org.springframework.security.config.Customizer;
// import org.springframework.security.config.annotation.web.builders.HttpSecurity;
// import org.springframework.security.web.SecurityFilterChain;
// import org.springframework.security.authentication.AuthenticationProvider;
// import java.util.ArrayList;
// import java.util.List;

// @Configuration
// public class SecurityConfiguration {

//     @Value("${jwt.secret}")
//     private String jwtSecret;

//     @Bean
//     public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
//         JwtAuthenticationFilter filter = new JwtAuthenticationFilter(jwtSecret);

//         http.csrf(csrf -> csrf.disable())
//                 .authorizeHttpRequests(registry -> registry
//                         .requestMatchers(HttpMethod.GET, "/actuator/health").permitAll()
//                         .anyRequest().authenticated())
//                 .addFilterBefore(filter, org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter.class)
//                 .httpBasic(Customizer.withDefaults());

//         return http.build();
//     }

//     // Dummy AuthenticationManager (token already verified by filter)
//     // @Bean
//     // public AuthenticationManager authenticationManager() {
//     //     // Create an empty list of AuthenticationProvider
//     //     List<AuthenticationProvider> providers = new ArrayList<>();
//     //     return new ProviderManager(providers); // Pass the list to the ProviderManager
//     // }
// }


package org.edda.userservice.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.ProviderManager;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.authentication.AuthenticationProvider;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import java.util.ArrayList;
import java.util.List;

@Configuration
public class SecurityConfiguration {

    @Value("${jwt.secret}")
    private String jwtSecret;

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        JwtAuthenticationFilter filter = new JwtAuthenticationFilter(jwtSecret);

        http
            .csrf(csrf -> csrf.disable())
            .cors(Customizer.withDefaults())      // <-- add this line
            .authorizeHttpRequests(registry -> registry
                    .requestMatchers(HttpMethod.GET, "/actuator/health").permitAll()
                    .anyRequest().authenticated())
            .addFilterBefore(filter,
                org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }

    /** CORS rules */
    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration cfg = new CorsConfiguration();
        cfg.setAllowedOriginPatterns(List.of("*"));
        cfg.setAllowedMethods(List.of("GET","POST","PUT","DELETE","OPTIONS"));
        cfg.setAllowedHeaders(List.of("*"));
        cfg.setAllowCredentials(true);

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", cfg);
        return source;
    }
}

