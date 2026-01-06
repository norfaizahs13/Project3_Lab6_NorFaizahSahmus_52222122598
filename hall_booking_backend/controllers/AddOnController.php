<?php
include '../config/db.php';

// Get all add-ons
function getAddOns() {
    global $conn;
    $sql = "SELECT * FROM addons";
    $result = $conn->query($sql);
    $addons = [];
    if ($result->num_rows > 0) {
        while($row = $result->fetch_assoc()) {
            $addons[] = $row;
        }
    }
    return $addons;
}

$allAddOns = getAddOns();
echo json_encode($allAddOns);
?>
