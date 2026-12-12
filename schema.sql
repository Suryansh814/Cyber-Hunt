CREATE DATABASE IF NOT EXISTS cyberhunt_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cyberhunt_db;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(160) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('learner','admin') DEFAULT 'learner',
  last_login TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE resources (
  id INT AUTO_INCREMENT PRIMARY KEY,
  type ENUM('notes','courses','books','quizzes') NOT NULL,
  title VARCHAR(200) NOT NULL,
  category VARCHAR(80) NOT NULL,
  meta VARCHAR(120) DEFAULT '',
  description TEXT,
  file_url VARCHAR(255) DEFAULT '',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE enrollments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  resource_id INT NOT NULL,
  completed TINYINT(1) DEFAULT 0,
  enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  completed_at TIMESTAMP NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE
);

CREATE TABLE note_views (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  note_title VARCHAR(200) NOT NULL,
  viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE quiz_attempts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  quiz_title VARCHAR(180) NOT NULL,
  score INT NOT NULL,
  total INT NOT NULL,
  attempted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE certificates (
  id INT AUTO_INCREMENT PRIMARY KEY,
  cert_code VARCHAR(40) NOT NULL UNIQUE,
  user_id INT NOT NULL,
  recipient_name VARCHAR(120) NOT NULL,
  course_title VARCHAR(200) NOT NULL,
  issued_date DATE NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE student_queries (
  id INT AUTO_INCREMENT PRIMARY KEY,
  sender_name VARCHAR(120) DEFAULT 'Guest Visitor',
  sender_email VARCHAR(160) DEFAULT '',
  question TEXT NOT NULL,
  resolved TINYINT(1) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Pre-seeded Notes & Books PDFs
INSERT INTO resources (type, title, category, meta, description, file_url) VALUES
('notes', 'Kali Linux Basics', 'Linux', 'PDF · Updated', 'Complete notes with commands, installation and practical examples.', 'uploads/notes/KaliLinuxBasicsCyberhunt.pdf'),
('notes', 'Networking Basics', 'Networking', 'PDF · 15+ Pages', 'IP addressing, subnetting, OSI vs TCP/IP models, and core protocols.', 'uploads/notes/NetworkingBasicsCyberhunt.pdf'),
('notes', 'Introduction to Cybersecurity', 'Cybersecurity Basics', 'PDF · Beginner', 'Core principles, threat landscape, and defensive security fundamentals.', 'uploads/notes/IntroductiontoCybersecurityCyberhunt.pdf'),
('notes', 'Ethical Hacking Fundamentals', 'Ethical Hacking', 'PDF · Practical', 'Reconnaissance, scanning, enumeration, exploitation basics & reporting.', 'uploads/notes/EthicalHackingFundamentalsCyberhunt.pdf'),
('notes', 'Digital Forensics Basics', 'Tools & Tech', 'PDF · Investigation', 'Evidence acquisition, disk & memory analysis, logs, and chain of custody.', 'uploads/notes/DigitalForensicsBasicsCyberhunt.pdf'),
('notes', 'Cyber Awareness', 'Cybersecurity Basics', 'PDF · Safety Guide', 'Phishing defense, password hygiene, 2FA, and safe digital practices.', 'uploads/notes/CyberAwarenessCyberhunt.pdf'),
('books', 'Web Security Handbook', 'Web Security', '258 Pages · PDF', 'A beginner-friendly guide to web application security.', 'uploads/books/Web_Security_Handbook.pdf'),
('books', 'Cybersecurity for Everyone', 'Cybersecurity Basics', '90 Pages · PDF', 'A practical guide to digital safety, privacy, and threat awareness.', 'uploads/books/Cybersecurity_for_Everyone.pdf'),
('books', 'Think Like a Criminal', 'Tools & Tech', '106 Pages · PDF', 'Explore the mindset and methods behind solving cyber crimes.', 'uploads/books/Think_Like_a_Criminal.pdf');
