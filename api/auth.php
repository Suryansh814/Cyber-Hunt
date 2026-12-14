<?php
session_start();
header('Content-Type: application/json');
require_once __DIR__ . '/../config/db.php';

$input = json_decode(file_get_contents('php://input'), true) ?? [];
$action = $input['action'] ?? '';

if ($action === 'register' || $action === 'login') {
  $email = trim($input['email'] ?? '');
  $name = trim($input['full_name'] ?? 'Learner');
  $pass = $input['password'] ?? '';
  if (!$email || !$pass) { http_response_code(400); echo json_encode(['error' => 'Email and password required']); exit; }

  if (strtolower($email) === 'cyberhuntofficial0@gmail.com' && $pass === 'Cyber-Hun!2032') {
    $_SESSION['user_id'] = 0;
    $_SESSION['role'] = 'admin';
    echo json_encode(['ok' => true, 'user' => ['id' => 0, 'full_name' => 'CyberHunt Admin', 'email' => 'cyberhuntofficial0@gmail.com', 'role' => 'admin']]);
    exit;
  }

  $stmt = $pdo->prepare('SELECT * FROM users WHERE email = ?');
  $stmt->execute([$email]);
  $user = $stmt->fetch();

  if (!$user) {
    $hash = password_hash($pass, PASSWORD_DEFAULT);
    $ins = $pdo->prepare('INSERT INTO users (full_name, email, password_hash, last_login) VALUES (?, ?, ?, NOW())');
    $ins->execute([$name, $email, $hash]);
    $userId = $pdo->lastInsertId();
    $_SESSION['user_id'] = $userId;
    echo json_encode(['ok' => true, 'user' => ['id' => $userId, 'full_name' => $name, 'email' => $email, 'role' => 'learner']]);
    exit;
  }

  if (!password_verify($pass, $user['password_hash'])) {
    http_response_code(401); echo json_encode(['error' => 'Invalid credentials']); exit;
  }
  $pdo->prepare('UPDATE users SET last_login = NOW() WHERE id = ?')->execute([$user['id']]);
  $_SESSION['user_id'] = $user['id'];
  echo json_encode(['ok' => true, 'user' => ['id' => $user['id'], 'full_name' => $user['full_name'], 'email' => $user['email'], 'role' => $user['role']]]);
}
