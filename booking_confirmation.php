<?php
session_start();

if (isset($_SESSION['car_model']) && isset($_SESSION['pickup_location']) && isset($_SESSION['pickup_date']) && isset($_SESSION['pickup_time'])) {
    $car_model = $_SESSION['car_model']; // inki value retreve karo and local variable mein daldo
    $pickup_location = $_SESSION['pickup_location'];
    $pickup_date = $_SESSION['pickup_date'];
    $pickup_time = $_SESSION['pickup_time'];  
} else {
    
    header("Location: search_cars.php");
    exit;
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking Confirmation</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="booking-container">
        <h1>Your booking has been confirmed!</h1>
        <p>Thank you for booking with us. Your booking details are as follows:</p>

        <div class="details">
            <label for="car-model">Car Model:</label>
            <p id="car-model"><?php echo htmlspecialchars($car_model); ?></p>

            <label for="pickup-location">Pickup Location:</label>
            <p id="pickup-location"><?php echo htmlspecialchars($pickup_location); ?></p>

            <label for="pickup-date">Pickup Date:</label>
            <p id="pickup-date"><?php echo htmlspecialchars($pickup_date); ?></p>

            <label for="pickup-time">Pick-up Time:</label>
            <p id="pickup-time"><?php echo htmlspecialchars($pickup_time); ?></p> <!-- Display Pick-up Time -->
        </div>

        <a href="dashboard.php" class="back-btn">Go back to Dashboard</a>
    </div>
</body>
</html>
