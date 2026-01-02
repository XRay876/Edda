package org.edda.userservice.config;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.Collections;

import javax.crypto.SecretKey;

import org.springframework.http.HttpHeaders;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private final SecretKey signingKey;

    public JwtAuthenticationFilter(String secret) {
        /*
         * HS256 needs a *real* 256‑bit key.
         * If you keep plain text in JWT_SECRET, build a key from its bytes;
         * if you prefer Base64‑encoded secrets, decode first:
         * byte[] keyBytes = Decoders.BASE64.decode(secret);
         */
        byte[] keyBytes = secret.getBytes(StandardCharsets.UTF_8);
        this.signingKey = Keys.hmacShaKeyFor(keyBytes);
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {

        String header = request.getHeader(HttpHeaders.AUTHORIZATION);

        if (header != null && header.startsWith("Bearer ")) {
            String token = header.substring(7);
            try {
                Claims claims = Jwts.parserBuilder()
                                    .setSigningKey(signingKey)
                                    .build()
                                    .parseClaimsJws(token)
                                    .getBody();

                String userId = claims.get("user_id", String.class);

                var auth = new UsernamePasswordAuthenticationToken(
                                 userId, null, Collections.emptyList());

                SecurityContextHolder.getContext().setAuthentication(auth);

            } catch (Exception ex) {
                // optional: log reason
                // logger.debug("JWT rejected: {}", ex.getMessage());
            }
        }
        chain.doFilter(request, response);
    }
}
