package com.eticaret.config;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;

import java.util.Arrays;
import java.util.Set;

// Yönetim CRUD işlemleri yalnızca dev profili aktifken ve localhost üzerinden gelen isteklere açıktır.
@Component
public class AdminGuard {

    private static final Set<String> LOCAL_ADDRS = Set.of("127.0.0.1", "0:0:0:0:0:0:0:1", "::1");
    private static final Set<String> LOCAL_HOSTS = Set.of("localhost", "127.0.0.1", "::1");

    private final boolean adminEnabled;
    private final Environment environment;

    public AdminGuard(
            @Value("${app.admin.enabled:false}") boolean adminEnabled,
            Environment environment) {
        this.adminEnabled = adminEnabled;
        this.environment = environment;
    }

    public boolean isAllowed(HttpServletRequest request) {
        boolean isDevProfile = Arrays.asList(environment.getActiveProfiles()).contains("dev");
        String remoteAddr = request.getRemoteAddr();
        String serverName = request.getServerName() == null ? "" : request.getServerName().toLowerCase();

        boolean isLocalhost = LOCAL_ADDRS.contains(remoteAddr) && LOCAL_HOSTS.contains(serverName);
        return adminEnabled && isDevProfile && isLocalhost;
    }

    public void requireAllowed(HttpServletRequest request) {
        if (!isAllowed(request)) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "Yönetim işlemleri yalnızca yerel geliştirme (dev + localhost) ortamında etkindir."
            );
        }
    }
}
