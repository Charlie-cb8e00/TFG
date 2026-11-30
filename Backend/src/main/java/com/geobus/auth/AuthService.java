package com.geobus.auth;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.Optional;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import com.geobus.usuarios.Usuario;
import com.geobus.usuarios.UsuarioRepository;

@Service
public class AuthService {

    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;

    public AuthService(UsuarioRepository usuarioRepository, PasswordEncoder passwordEncoder) {
        this.usuarioRepository = usuarioRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public Optional<Usuario> iniciarSesion(InicioSesionRequest request) {
        if (excedeLimiteBcrypt(request.contrasena())) {
            return Optional.empty();
        }
        String correo = normalizarCorreo(request.correo());
        Optional<Usuario> usuario = usuarioRepository.findByCorreoIgnoreCase(correo);
        if (usuario.isEmpty() || !passwordEncoder.matches(request.contrasena(), usuario.get().getContrasenaHash())) {
            return Optional.empty();
        }
        return usuario;
    }

    public Optional<Usuario> registrar(RegistroRequest request) {
        if (excedeLimiteBcrypt(request.contrasena())) {
            throw new IllegalArgumentException("La contraseña no puede superar 72 bytes.");
        }
        String correo = normalizarCorreo(request.correo());
        if (usuarioRepository.findByCorreoIgnoreCase(correo).isPresent()) {
            return Optional.empty();
        }

        Usuario usuario = usuarioRepository.save(
                new Usuario(request.nombre().trim(), correo, passwordEncoder.encode(request.contrasena())));
        return Optional.of(usuario);
    }

    public Optional<Usuario> buscarPorId(Long id) {
        return usuarioRepository.findById(id);
    }

    private String normalizarCorreo(String correo) {
        return correo.trim().toLowerCase(Locale.ROOT);
    }

    private boolean excedeLimiteBcrypt(String contrasena) {
        return contrasena.getBytes(StandardCharsets.UTF_8).length > 72;
    }
}
