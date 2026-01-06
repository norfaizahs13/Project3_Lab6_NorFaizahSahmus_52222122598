<?php
include '../config/db.php';

// Get all halls
function getHalls() {
    global $conn;
    $sql = "SELECT * FROM halls";
    $result = $conn->query($sql);
    $halls = [];
    if ($result->num_rows > 0) {
        while($row = $result->fetch_assoc()) {
            $halls[] = $row;
        }
    }
    return $halls;
}

// Example usage
$allHalls = getHalls();
echo json_encode($allHalls);
?>
