<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST");
header("Access-Control-Allow-Headers: Content-Type");

include '../config/db.php';

$endpoint = $_GET['endpoint'] ?? null;

function fetchAll($conn, $table) {
    $result = $conn->query("SELECT * FROM $table");
    $data = [];
    if ($result && $result->num_rows > 0) {
        while ($row = $result->fetch_assoc()) {
            $data[] = $row;
        }
    }
    return $data;
}

// Insert booking + selected add-ons
function createBookingWithAddons($conn) {
    $input = json_decode(file_get_contents('php://input'), true);

    if (!$input) {
        echo json_encode(['success' => false, 'message' => 'Invalid input']);
        return;
    }

    // ✅ Using your preferred status mapping
    $user_id      = $input['user_id'];
    $hall_id      = $input['hall_id'];
    $booking_date = $input['booking_date'];
    $start_time   = $input['start_time'];
    $end_time     = $input['end_time'];
    $total_price  = $input['total_price'];
    $status       = $input['status']; //  Keeps the status sent from Flutter
    $addons       = $input['addons'] ?? []; // Array of addon IDs, e.g., [1, 2]

    $conn->begin_transaction(); // Start transaction to ensure data integrity

    try {
        // 1️⃣ Insert Main Booking
        $stmt = $conn->prepare("INSERT INTO bookings (user_id, hall_id, booking_date, start_time, end_time, total_price, status) VALUES (?, ?, ?, ?, ?, ?, ?)");
        $stmt->bind_param("issssds", $user_id, $hall_id, $booking_date, $start_time, $end_time, $total_price, $status);
        $stmt->execute();
        
        // 2️⃣ Get the ID of the booking we just inserted
        $new_booking_id = $conn->insert_id; 
        $stmt->close();

        // 3️⃣ Insert selected add-ons into 'booking_addons' junction table
        if (!empty($addons)) {
            $stmtAddon = $conn->prepare("INSERT INTO booking_addons (booking_id, addon_id) VALUES (?, ?)");
            foreach ($addons as $addon_id) {
                $stmtAddon->bind_param("ii", $new_booking_id, $addon_id);
                $stmtAddon->execute();
            }
            $stmtAddon->close();
        }

        $conn->commit();
        echo json_encode(['success' => true, 'booking_id' => $new_booking_id]);

    } catch (Exception $e) {
        $conn->rollback();
        echo json_encode(['success' => false, 'message' => 'Failed: ' . $e->getMessage()]);
    }
}
switch($endpoint) {
    case 'halls':
        echo json_encode(fetchAll($conn, 'halls'));
        break;

    case 'addons':
        echo json_encode(fetchAll($conn, 'addons'));
        break;

    case 'users':
        echo json_encode(fetchAll($conn, 'users'));
        break;

    case 'bookings':
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        createBookingWithAddons($conn);
    } else {
        // Fetch ALL for testing to see if the connection works
        $sql = "SELECT b.*, h.name as hallName 
                FROM bookings b 
                JOIN halls h ON b.hall_id = h.id";
        
        $result = $conn->query($sql);
        $data = [];
        while ($row = $result->fetch_assoc()) {
            $data[] = $row;
        }
        echo json_encode($data);
    }
    break;
	
	case 'update_booking':
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $input = json_decode(file_get_contents('php://input'), true);
        
        $booking_id   = $input['id']; // This is the 'booking_id' from your table
        $booking_date = $input['booking_date'];
        $start_time   = $input['start_time'];
        $end_time     = $input['end_time'];

        // SQL Query to update the record
        $stmt = $conn->prepare("UPDATE bookings SET booking_date = ?, start_time = ?, end_time = ? WHERE booking_id = ?");
        $stmt->bind_param("sssi", $booking_date, $start_time, $end_time, $booking_id);

        if ($stmt->execute()) {
            echo json_encode(['success' => true, 'message' => 'Booking updated successfully']);
        } else {
            echo json_encode(['success' => false, 'message' => $stmt->error]);
        }
        $stmt->close();
    }
    break;
	
	case 'cancel_booking':
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        // 1. Get the booking ID from the Flutter request
        $input = json_decode(file_get_contents('php://input'), true);
        $booking_id = $input['id'];

        if (!$booking_id) {
            echo json_encode(['success' => false, 'message' => 'Missing booking ID']);
            return;
        }

        // 2. Prepare the Update statement
        // Note: Using 'CANCELLED' in uppercase to stay consistent
        $stmt = $conn->prepare("UPDATE bookings SET status = 'CANCELLED' WHERE booking_id = ?");
        $stmt->bind_param("i", $booking_id);

        if ($stmt->execute()) {
            echo json_encode(['success' => true, 'message' => 'Booking cancelled successfully']);
        } else {
            echo json_encode(['success' => false, 'message' => $stmt->error]);
        }
        $stmt->close();
    }
    break;

    default:
        echo json_encode([
            'success' => false,
            'message' => 'Invalid endpoint. Available endpoints: halls, addons, users, bookings'
        ]);
        break;
}

$conn->close();
?>
