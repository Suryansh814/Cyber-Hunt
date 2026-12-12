<?php
header('Content-Type: application/json');
require_once __DIR__ . '/../config/db.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
  $rows = $pdo->query('SELECT * FROM resources ORDER BY id DESC')->fetchAll();
  echo json_encode(['resources' => $rows]);
  exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
  $type = $_POST['type'] ?? 'notes';
  $title = trim($_POST['title'] ?? '');
  $category = trim($_POST['category'] ?? 'General');
  $desc = trim($_POST['description'] ?? '');
  $fileUrl = '';
  if (!empty($_FILES['file']['name'])) {
    $safe = time() . '_' . preg_replace('/[^a-zA-Z0-9._-]/', '_', $_FILES['file']['name']);
    move_uploaded_file($_FILES['file']['tmp_name'], __DIR__ . '/../uploads/' . $safe);
    $fileUrl = 'uploads/' . $safe;
  }
  $stmt = $pdo->prepare('INSERT INTO resources (type, title, category, meta, description, file_url) VALUES (?, ?, ?, ?, ?, ?)');
  $stmt->execute([$type, $title, $category, $fileUrl ? 'PDF / File' : 'Resource', $desc, $fileUrl]);
  echo json_encode(['ok' => true, 'id' => $pdo->lastInsertId()]);
}
