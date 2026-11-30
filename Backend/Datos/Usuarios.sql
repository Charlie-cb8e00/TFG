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
 crypt('Alejandro123', gen_salt('bf'))),

('Carlos Beltran Howe', 'charliehowe575@gmail.com',
 crypt('carlos123', gen_salt('bf'))),

('Sergio Medina', 'smedcor0103@g.educaand.es',
 crypt('sergio123', gen_salt('bf'))),

('Francisco Javier Rodriguez', 'frodpla916@g.educaand.es',
 crypt('francisco javier123', gen_salt('bf'))),

('Marcos Hidalgo', 'mhidgar0410@g.educaand.es',
 crypt('marcos123', gen_salt('bf'))),

('Israel Fernandez', 'israel1234@g.educaand.es',
 crypt('israel123', gen_salt('bf')));