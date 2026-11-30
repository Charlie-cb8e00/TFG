CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO usuario (nombre, correo, contrasena)
VALUES
('Carlos Rodríguez', 'carlos.rodriguez@gmail.com',
 crypt('Carlos123', gen_salt('bf'))),

('María Fernández', 'maria.fernandez@gmail.com',
 crypt('Maria123', gen_salt('bf'))),

('Daniel García', 'daniel.garcia@gmail.com',
 crypt('Daniel123', gen_salt('bf'))),

('Laura Sánchez', 'laura.sanchez@gmail.com',
 crypt('Laura123', gen_salt('bf'))),

('Alejandro Martín', 'alejandro.martin@gmail.com',
 crypt('Alejandro123', gen_salt('bf')));