-- Volume d'eau du bac de l'utilisateur : 150 L (conseils de dosage Balling), modifiable dans Pompes doseuses › Conseils.
UPDATE `dosing_balling` SET `tank_liters` = 150 WHERE `id` = 1 AND `tank_liters` = 0;
