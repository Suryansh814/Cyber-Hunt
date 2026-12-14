<?php
session_start();
header('Content-Type: application/json');
require_once __DIR__ . '/../config/db.php';

if ($_SERVER['REQUEST_METHOD'] === 'DELETE') {
  $input = json_decode(file_get_contents('php://input'), true) ?? [];
  $id = (int)($input['user_id'] ?? 0);
  if ($id > 0) {
    $pdo->prepare('DELETE FROM users WHERE id = ? AND role != "admin"')->execute([$id]);
  }
  echo json_encode(['ok' => true]);
  exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
  $input = json_decode(file_get_contents('php://input'), true) ?? [];
  if (!empty($input['question'])) {
    $stmt = $pdo->prepare('INSERT INTO student_queries (sender_name, sender_email, question) VALUES (?, ?, ?)');
    $stmt->execute([$input['name'] ?? 'Guest', $input['email'] ?? '', $input['question']]);
    echo json_encode(['ok' => true]);
    exit;
  }
}

$sql = "SELECT u.id, u.full_name, u.email, u.last_login,
  (SELECT COUNT(*) FROM enrollments e WHERE e.user_id = u.id) AS enrolled_count,
  (SELECT COUNT(*) FROM enrollments e WHERE e.user_id = u.id AND e.completed = 1) AS completed_count,
  (SELECT COUNT(*) FROM certificates c WHERE c.user_id = u.id) AS cert_count
  FROM users u ORDER BY u.last_login DESC";
$queries = $pdo->query("SELECT * FROM student_queries ORDER BY created_at DESC LIMIT 100")->fetchAll();
echo json_encode(['candidates' => $pdo->query($sql)->fetchAll(), 'queries' => $queries]);
