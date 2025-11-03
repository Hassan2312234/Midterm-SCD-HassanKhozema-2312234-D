<?php
session_start();

if (!isset($_SESSION['user_id'])) {
    header("Location: login.php");
    exit;
}

$location = $_GET['pickup_location'] ?? 'Karachi Airport';
$date = $_GET['pickup_date'] ?? date('Y-m-d');

$available_cars = [
    ['car_id' => 1, 'car_model' => 'Toyota Corolla', 'price' => '50 USD/day', 'image' => 'corolla economy.jpg'],
    ['car_id' => 2, 'car_model' => 'Nissan Qashqai', 'price' => '60 USD/day', 'image' => 'Nissan Qashqai.jpg'],
    ['car_id' => 3, 'car_model' => 'MG MG3', 'price' => '45 USD/day', 'image' => 'MG.jpg'],
    ['car_id' => 4, 'car_model' => 'Honda Civic', 'price' => '55 USD/day', 'image' => 'honda civic.jpg'],
    ['car_id' => 5, 'car_model' => 'BMW X5', 'price' => '120 USD/day', 'image' => 'BMW X5.jpg'],
    ['car_id' => 6, 'car_model' => 'Mercedes-Benz AMG', 'price' => '150 USD/day', 'image' => 'Mercedes AMGjpg.jpg']
];
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Car Rental Search Results</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="search-results-container">
        <h2>Available Cars in <?php echo $location; ?> on <?php echo $date; ?></h2>

        <div class="car-cards-container">
            <?php foreach ($available_cars as $car): ?>
                <div class="car-card" style="background-image: url('Images/<?php echo $car['image']; ?>');">
                    <div class="car-info">
                        <h3><?php echo htmlspecialchars($car['car_model']); ?></h3>
                        <p><strong>Price:</strong> <?php echo $car['price']; ?></p>
                        <p><strong>Pickup Location:</strong> <?php echo $location; ?></p>
                        <p><strong>Pickup Date:</strong> <?php echo $date; ?></p>
                        <a href="booking.php?car_id=<?php echo $car['car_id']; ?>&car_model=<?php echo urlencode($car['car_model']); ?>&price=<?php echo urlencode($car['price']); ?>&pickup_location=<?php echo urlencode($location); ?>&pickup_date=<?php echo urlencode($date); ?>" class="select-car-btn">Select Car</a>
                    </div>
                </div>
            <?php endforeach; ?>
        </div>

        <a href="dashboard.php" class="back-btn">Back to Dashboard</a>
    </div>
</body>
</html>
