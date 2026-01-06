<?php
include '../config/db.php';

// Get all bookings
function getBookings() {
    global $conn;
    $sql = "SELECT * FROM bookings";
    $result = $conn->query($sql);
    $bookings = [];
    if ($result->num_rows > 0) {
        while($row = $result->fetch_assoc()) {
            $bookings[] = $row;
        }
    }
    return $bookings;
}

// Insert a new booking
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $user_id = $_POST['user_id'];
    $hall_id = $_POST['hall_id'];
    $booking_date = $_POST['booking_date'];
    $start_time = $_POST['start_time'];
    $end_time = $_POST['end_time'];
    $total_price = $_POST['total_price'];
    $status = 'PENDING';

    $stmt = $conn->prepare("INSERT INTO bookings (user_id, hall_id, booking_date, start_time, end_time, total_price, status) VALUES (?, ?, ?, ?, ?, ?, ?)");
    $stmt->bind_param("iissdis", $user_id, $hall_id, $booking_date, $start_time, $end_time, $total_price, $status);

    if ($stmt->execute()) {
        echo json_encode(['success' => true, 'message' => 'Booking created']);
    } else {
        echo json_encode(['success' => false, 'message' => 'Failed to create booking']);
    }

    $stmt->close();
}
?>
