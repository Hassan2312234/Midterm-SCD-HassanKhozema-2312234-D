<?php
session_start();

if (!isset($_SESSION['user_id'])) {
    header("Location: login.php");
    exit;
}

$user_name = $_SESSION['name'];  

$conn = new mysqli('localhost', 'root', '', 'car_rental_system');
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

if (isset($_GET['delete_booking_id'])) {
    $delete_booking_id = $_GET['delete_booking_id'];
    $delete_sql = "DELETE FROM bookings WHERE booking_id = $delete_booking_id AND user_id = " . $_SESSION['user_id'];
    if ($conn->query($delete_sql) === TRUE) {
        header("Location: dashboard.php");
        exit;
    } else {
        echo "Error: " . $conn->error;
    }
}

$sql = "SELECT b.booking_id, c.car_name AS car_model, b.pickup_location, b.pickup_date, b.pickup_time 
        FROM bookings b
        JOIN cars c ON b.car_id = c.car_id
        WHERE b.user_id = {$_SESSION['user_id']}";
$result = $conn->query($sql);
$bookings = $result->fetch_all(MYSQLI_ASSOC);

$conn->close();
?>











<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Car Rental Dashboard</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="dashboard-container">
        <div class="header">
            <h2>Welcome, <?php echo htmlspecialchars($user_name); ?>!</h2> <!-- Display the logged-in user's name -->
        </div>

        <div class="search-container">
            <h3>Find Your Perfect Car Rental</h3>
            <form method="GET" action="search_cars.php">
                <div class="input-container">
                    <input type="text" name="pickup_location" placeholder="Enter pick-up location" required>
                    <input type="date" name="pickup_date" required>
                    <button type="submit">Find Cars</button>
                </div>
            </form>
        </div>

        <div class="bookings-container">
            <h3>Your Upcoming Bookings</h3>

            <?php if (count($bookings) > 0) { ?>
                <?php foreach ($bookings as $booking) { ?>
                    <div class="booking-card">
                        <div class="card-content">
                            <strong>Car Model:</strong> <?php echo htmlspecialchars($booking['car_model']); ?><br>
                            <strong>Pickup Date:</strong> <?php echo htmlspecialchars($booking['pickup_date']); ?><br>
                            <strong>Pickup Location:</strong> <?php echo htmlspecialchars($booking['pickup_location']); ?><br>
                            <strong>Pickup Time:</strong> <?php echo htmlspecialchars($booking['pickup_time']); ?><br>
                            <a href="dashboard.php?delete_booking_id=<?php echo $booking['booking_id']; ?>" class="delete-btn">Delete</a>
                        </div>
                    </div>
                <?php } ?>
            <?php } else { ?>
                <p>You have no upcoming bookings.</p>
            <?php } ?>
        </div>

        <div class="logout-container">
            <a href="logout.php">Logout</a>
        </div>
    </div>
</body>
</html>
