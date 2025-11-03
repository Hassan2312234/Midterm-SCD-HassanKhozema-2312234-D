<?php
session_start();

if (isset($_GET['car_id']) && isset($_GET['car_model']) && isset($_GET['price']) && isset($_GET['pickup_location']) && isset($_GET['pickup_date'])) {

    $_SESSION['car_id'] = $_GET['car_id'];
    $_SESSION['car_model'] = $_GET['car_model'];
    $_SESSION['price'] = $_GET['price'];
    $_SESSION['pickup_location'] = $_GET['pickup_location'];
    $_SESSION['pickup_date'] = $_GET['pickup_date'];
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
    <title>Car Booking</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="booking-container">
        <h2>Booking Details for <?php echo htmlspecialchars($_SESSION['car_model']); ?></h2>

        <form action="process_booking.php" method="POST">
            <div class="booking-details">
                <!-- Car Model -->
                <div class="detail-item">
                    <label for="car-model">Car Model:</label>
                    <input type="text" name="car_model" value="<?php echo htmlspecialchars($_SESSION['car_model']); ?>" readonly>
                </div>

                <div class="detail-item">
                    <label for="price">Price:</label>
                    <input type="text" name="price" value="<?php echo htmlspecialchars($_SESSION['price']); ?>" readonly>
                </div>

                <div class="detail-item">
                    <label for="pickup-location">Pickup Location:</label>
                    <input type="text" name="pickup_location" value="<?php echo htmlspecialchars($_SESSION['pickup_location']); ?>" readonly>
                </div>

                <div class="detail-item">
                    <label for="pickup-date">Pickup Date:</label>
                    <input type="date" name="pickup_date" value="<?php echo htmlspecialchars($_SESSION['pickup_date']); ?>" required>
                </div>

                <div class="detail-item">
                    <label for="pickup-time">Pick-up Time:</label>
                    <input type="time" name="pickup_time" required>
                </div>
            </div>

            <input type="hidden" name="car_id" value="<?php echo $_SESSION['car_id']; ?>">

            <button type="submit" class="confirm-btn">Confirm Booking</button>
        </form>

        <a href="search_cars.php" class="back-btn">Back to Search</a>
    </div>
</body>
</html>
