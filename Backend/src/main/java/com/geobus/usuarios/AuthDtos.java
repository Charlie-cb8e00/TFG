package com.geobus.usuarios;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public final class AuthDtos {

    private AuthDtos() {
    }

    public record RegistroRequest(
            @NotBlank @Size(max = 100) String nombre,
            @NotBlank @Email @Size(max = 150) String correo,
            @NotBlank @Size(min = 8, max = 72) String contrasena) {
    }

    public record LoginRequest(
            @NotBlank @Email @Size(max = 150) String correo,
            @NotBlank @Size(max = 72) String contrasena) {
    }

    public record UsuarioResponse(Long id, String nombre, String correo) {
    }
}
