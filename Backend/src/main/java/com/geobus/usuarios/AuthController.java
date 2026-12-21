package com.geobus.usuarios;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AuthController {

    public record RegistroRequest(
            @NotBlank String nombre,
            @Email @NotBlank String correo,
            @NotBlank String contrasena
    ) {
    }

    public record LoginRequest(
            @Email @NotBlank String correo,
            @NotBlank String contrasena
    ) {
    }

    public record UsuarioResponse(
            Long id,
            String nombre,
            String correo
    ) {
    }

    private final UsuarioRepository usuarioRepository;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    public AuthController(UsuarioRepository usuarioRepository) {
        this.usuarioRepository = usuarioRepository;
    }

    @PostMapping("/registro")
    public ResponseEntity<?> registrar(@Valid @RequestBody RegistroRequest request) {
        String correoNormalizado = request.correo().trim().toLowerCase();
        if (usuarioRepository.existsByCorreoIgnoreCase(correoNormalizado)) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body("Ya existe un usuario registrado con ese correo.");
        }

        Usuario nuevo = new Usuario(
                request.nombre().trim(),
                correoNormalizado,
                passwordEncoder.encode(request.contrasena())
        );
        Usuario guardado = usuarioRepository.save(nuevo);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(new UsuarioResponse(guardado.getId(), guardado.getNombre(), guardado.getCorreo()));
    }

    @PostMapping("/login")
    public ResponseEntity<?> iniciarSesion(@Valid @RequestBody LoginRequest request) {
        String correoNormalizado = request.correo().trim().toLowerCase();
        Usuario usuario = usuarioRepository.findByCorreoIgnoreCase(correoNormalizado).orElse(null);

        if (usuario == null || !passwordEncoder.matches(request.contrasena(), usuario.getContrasenaHash())) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body("Correo o contraseña incorrectos.");
        }

        return ResponseEntity.ok(
                new UsuarioResponse(usuario.getId(), usuario.getNombre(), usuario.getCorreo())
        );
    }
}