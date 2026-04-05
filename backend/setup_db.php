<?php
$host = "127.0.0.1";
$db_name = "movie_app_db";
$username = "root";
$password = "";

try {
    $conn = new PDO("mysql:host=" . $host . ";dbname=" . $db_name, $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $conn->exec("ALTER TABLE users ADD COLUMN username VARCHAR(255) DEFAULT NULL;");
    $conn->exec("ALTER TABLE users ADD COLUMN icon VARCHAR(255) DEFAULT NULL;");
    echo "Columns added successfully.";
} catch(PDOException $exception) {
    if (strpos($exception->getMessage(), "Duplicate column name") !== false) {
        echo "Columns already exist.";
    } else {
        echo "Error: " . $exception->getMessage();
    }
}
?>
