-- Question 1 (Analytical Question): Which trainers lead the most classes and have users who complete the most workouts? --

SELECT
    trainers.trainer_id,
    trainers.name AS trainer_name,
    COUNT(DISTINCT classes.class_id) AS number_of_classes,
    COUNT(workouts.workout_id) AS number_of_workouts
FROM trainers
LEFT JOIN classes
    ON trainers.trainer_id = classes.trainer_id
LEFT JOIN workouts
    ON classes.class_id = workouts.class_id
GROUP BY trainers.trainer_id, trainers.name
ORDER BY number_of_classes DESC, number_of_workouts DESC;

-- Standard Analytical Queries --
-- Question 1: Workout volume and intensity by workout_type --
SELECT 
    workout_type,
    COUNT(*) AS total_workouts,
    ROUND(AVG(duration_minutes), 1) AS avg_duration_minutes,
    ROUND(AVG(calories_burned), 1) AS avg_calories_burned
FROM workouts
GROUP BY workout_type
ORDER BY total_workouts DESC;


-- Question 2: Engagement by city --
SELECT
    u.city,
    COUNT(DISTINCT u.user_id) AS distinct_users,
    COUNT(w.workout_id) AS total_workouts,
    ROUND(AVG(w.duration_minutes), 1) AS avg_duration,
    ROUND(AVG(w.calories_burned), 1) AS avg_calories
FROM users u
JOIN workouts w ON u.user_id = w.user_id
GROUP BY u.city
ORDER BY total_workouts DESC;

-- Question 3: Top 10 users by total workout minutes --
SELECT 
    u.user_id,
    u.name,
    u.city,
    COUNT(w.workout_id) AS workout_count,
    SUM(w.duration_minutes) AS total_minutes,
    ROUND(AVG(w.calories_burned), 1) AS avg_calories
FROM users u
JOIN workouts w ON u.user_id = w.user_id
GROUP BY u.user_id, u.name, u.city
ORDER BY total_minutes DESC
LIMIT 10;

-- Question 4: Class type with highest attendance --
SELECT
    c.class_type,
    COUNT(w.workout_id) AS total_attendances
FROM classes c
LEFT JOIN workouts w
    ON w.class_id = c.class_id
   AND w.workout_type = 'class'
GROUP BY c.class_type
ORDER BY total_attendances DESC;

-- Question 5: Average calories burned per user --
SELECT
    u.user_id,
    u.name,
    ROUND(AVG(w.calories_burned), 1) AS avg_calories_per_workout,
    COUNT(w.workout_id) AS total_workouts
FROM users u
JOIN workouts w ON u.user_id = w.user_id
GROUP BY u.user_id, u.name
HAVING COUNT(w.workout_id) >= 5        
ORDER BY avg_calories_per_workout DESC;

-- Window Function Queries --
-- Question 1: Which users are the most engaged compared to others, based on total workouts completed? -- 
SELECT
    u.user_id,
    u.name AS user_name,
    COUNT(w.workout_id) AS total_workouts,
    RANK() OVER (ORDER BY COUNT(w.workout_id) DESC) AS engagement_rank
FROM users u
LEFT JOIN workouts w
    ON u.user_id = w.user_id
GROUP BY u.user_id, u.name;

-- Question 2: Which workout sessions burn significantly more calories than the average workout? -- 
SELECT
    workout_id,
    user_id,
    calories_burned,
    AVG(calories_burned) OVER () AS overall_avg_calories,
    calories_burned - AVG(calories_burned) OVER () AS above_or_below_average
FROM workouts;

