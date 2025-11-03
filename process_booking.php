<?php
session_start();

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $user_id = $_SESSION['user_id'];
    $car_id = $_POST['car_id'];
    $car_model = $_POST['car_model'];
    $pickup_location = $_POST['pickup_location'];
    $pickup_date = $_POST['pickup_date'];
    $pickup_time = $_POST['pickup_time'];
    $price = $_POST['price'];  
    
    $_SESSION['car_id'] = $car_id;
    $_SESSION['car_model'] = $car_model;
    $_SESSION['pickup_location'] = $pickup_location;
    $_SESSION['pickup_date'] = $pickup_date;
    $_SESSION['pickup_time'] = $pickup_time;
    $_SESSION['price'] = $price;  

    $conn = new mysqli('localhost', 'root', '', 'car_rental_system');
    if ($conn->connect_error) {
        die("Connection failed: " . $conn->connect_error);
    }

    $stmt = $conn->prepare("INSERT INTO bookings (user_id, car_id, car_model, pickup_location, pickup_date, pickup_time, price) VALUES (?, ?, ?, ?, ?, ?, ?)");
    $stmt->bind_param("iisssss", $user_id, $car_id, $car_model, $pickup_location, $pickup_date, $pickup_time, $price);

    if ($stmt->execute()) {
        header("Location: booking_confirmation.php");
    } else {
        echo "Error: " . $stmt->error;
    }

    $stmt->close();
    $conn->close();
}
?>
