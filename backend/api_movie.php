<?php
// EN TÊTES POUR LA COMMUNICATION AVEC APP FLUTTER (CHROME / ANDROID)
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

// INFOS DE CONNEXION XAMPP (Par défaut: root, sans mot de passe)
$host = "127.0.0.1";
$db_name = "movie_app_db"; // Le nom de la base à créer dans phpMyAdmin
$username = "root";
$password = "";

// 1. CONNEXION PDO
try {
    $conn = new PDO("mysql:host=" . $host . ";dbname=" . $db_name, $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch(PDOException $exception) {
    echo json_encode(["status" => "error", "message" => "Erreur de connexion MySQL : " . $exception->getMessage()]);
    exit();
}

// 2. RECUPERATION DES DONNEES POST (Flutter)
$action = isset($_POST['action']) ? $_POST['action'] : '';
$email = isset($_POST['email']) ? $_POST['email'] : '';
$pass = isset($_POST['password']) ? $_POST['password'] : '';

if(empty($action)) {
    echo json_encode(["status" => "error", "message" => "Aucune action spécifiée."]);
    exit();
}

// 3. LOGIQUE D'INSCRIPTION (REGISTER)
if ($action == 'register') {
    if(empty($email) || empty($pass)) {
        echo json_encode(["status" => "error", "message" => "Email et mot de passe requis."]);
        exit();
    }
    
    // Vérification compte existant
    $check_query = "SELECT id FROM users WHERE email = :email LIMIT 1";
    $stmt = $conn->prepare($check_query);
    $stmt->execute([':email' => $email]);
    
    if($stmt->rowCount() > 0) {
        echo json_encode(["status" => "error", "message" => "Cet email est déjà utilisé !"]);
        exit();
    }

    // Hash sécurisé
    $hashed_pass = password_hash($pass, PASSWORD_BCRYPT);

    $insert_query = "INSERT INTO users (email, password) VALUES (:email, :password)";
    $stmt2 = $conn->prepare($insert_query);
    
    if($stmt2->execute([':email' => $email, ':password' => $hashed_pass])) {
        echo json_encode(["status" => "success", "user_id" => $conn->lastInsertId(), "message" => "Compte créé."]);
    } else {
        echo json_encode(["status" => "error", "message" => "Echec de création du compte MySQL."]);
    }
} 
// 4. LOGIQUE DE CONNEXION (LOGIN)
else if ($action == 'login') {
    $login_query = "SELECT id, password, username, icon FROM users WHERE email = :email LIMIT 1";
    $stmt = $conn->prepare($login_query);
    $stmt->execute([':email' => $email]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($user && password_verify($pass, $user['password'])) {
        echo json_encode(["status" => "success", "user_id" => $user['id'], "username" => $user['username'], "icon" => $user['icon'], "message" => "Connexion MySQL réussie !"]);
    } else {
         echo json_encode(["status" => "error", "message" => "Mots de passes incorrects ou email introuvable."]);
    }
}
// 5. UPDATE PROFIL
else if ($action == 'update_profile') {
    $user_id = isset($_POST['user_id']) ? $_POST['user_id'] : '';
    $new_username = isset($_POST['username']) ? $_POST['username'] : '';
    $new_icon = isset($_POST['icon']) ? $_POST['icon'] : '';

    if(empty($user_id)) {
        echo json_encode(["status" => "error", "message" => "ID utilisateur requis."]);
        exit();
    }

    $update_query = "UPDATE users SET username = :username, icon = :icon WHERE id = :id";
    $stmt = $conn->prepare($update_query);
    
    if($stmt->execute([':username' => $new_username, ':icon' => $new_icon, ':id' => $user_id])) {
        echo json_encode(["status" => "success", "message" => "Profil mis à jour."]);
    } else {
        echo json_encode(["status" => "error", "message" => "Echec de mise à jour du profil."]);
    }
}
?>
