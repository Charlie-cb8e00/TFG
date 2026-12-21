package com.geobus.avisos;

import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.geobus.auth.AuthSession;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/avisos")
public class AvisoController {

    private final AvisoService avisoService;

    public AvisoController(AvisoService avisoService) {
        this.avisoService = avisoService;
    }

    @GetMapping
    public ResponseEntity<?> listar(HttpServletRequest request) {
        var userId = AuthSession.userId(request);
        if (userId.isEmpty()) {
            return noAutorizado();
        }
        List<AvisoResponse> avisos = avisoService.listar(userId.get());
        return ResponseEntity.ok(avisos);
    }

    @PostMapping
    public ResponseEntity<?> crear(
            @Valid @RequestBody AvisoRequest avisoRequest,
            HttpServletRequest request) {
        var userId = AuthSession.userId(request);
        if (userId.isEmpty()) {
            return noAutorizado();
        }
        return avisoService.crear(userId.get(), avisoRequest)
                .<ResponseEntity<?>>map(aviso -> ResponseEntity.status(HttpStatus.CREATED).body(aviso))
                .orElseGet(() -> ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> actualizar(
            @PathVariable Long id,
            @Valid @RequestBody AvisoRequest avisoRequest,
            HttpServletRequest request) {
        var userId = AuthSession.userId(request);
        if (userId.isEmpty()) {
            return noAutorizado();
        }
        return avisoService.actualizar(userId.get(), id, avisoRequest)
                .<ResponseEntity<?>>map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> eliminar(@PathVariable Long id, HttpServletRequest request) {
        var userId = AuthSession.userId(request);
        if (userId.isEmpty()) {
            return noAutorizado();
        }
        if (!avisoService.eliminar(userId.get(), id)) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.noContent().build();
    }

    private ResponseEntity<Map<String, String>> noAutorizado() {
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(Map.of("message", "No hay una sesión activa."));
    }
}
