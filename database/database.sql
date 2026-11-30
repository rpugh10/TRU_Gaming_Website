-- Import into an empty database selected in phpMyAdmin or the MySQL client.
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(250) NOT NULL,
    role ENUM('admin', 'member') NOT NULL DEFAULT 'member',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_users_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    real_name VARCHAR(100) NOT NULL,
    gamertag VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    program VARCHAR(100) NOT NULL,
    favorite_game VARCHAR(150) NOT NULL,
    gaming_platform VARCHAR(100) NOT NULL,
    join_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_members_gamertag (gamertag),
    UNIQUE KEY uq_members_email (email),
    CONSTRAINT fk_members_user FOREIGN KEY (user_id) REFERENCES users (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE events (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    event_name VARCHAR(200) NOT NULL,
    game_title VARCHAR(200) NOT NULL,
    event_date DATE NOT NULL,
    location VARCHAR(250) NOT NULL,
    max_players INT NOT NULL,
    CHECK (max_players > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE registrations (
    registration_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    event_id INT NOT NULL,
    UNIQUE KEY uq_registration_member_event (member_id, event_id),
    CONSTRAINT fk_registrations_member FOREIGN KEY (member_id) REFERENCES members (member_id),
    CONSTRAINT fk_registrations_event FOREIGN KEY (event_id) REFERENCES events (event_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
