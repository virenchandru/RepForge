<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\WorkoutEntryController;
use App\Http\Controllers\WorkoutSessionController;
use App\Http\Controllers\WorkoutTemplateController;
use App\Http\Controllers\TrainingProgramController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register'])
    ->middleware('throttle:5,1');

Route::post('/login', [AuthController::class, 'login'])
    ->middleware('throttle:5,1');

Route::middleware('auth:sanctum')->group(function (): void {
    Route::get('/user', function (Request $request) {
        return $request->user();
    });

    Route::patch('/user', [AuthController::class, 'updateProfile']);
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get(
        '/workout-sessions/previous-performance',
        [WorkoutSessionController::class, 'previousPerformance'],
    );
    Route::post('/workouts', [WorkoutEntryController::class, 'store']);
    Route::get('/workout-sessions', [WorkoutSessionController::class, 'index']);
    Route::post('/workout-sessions', [WorkoutSessionController::class, 'store']);
    Route::get('/workout-templates', [WorkoutTemplateController::class, 'index']);
    Route::post('/workout-templates', [WorkoutTemplateController::class, 'store']);
    Route::get('/workout-templates/{templateId}', [WorkoutTemplateController::class, 'show']);
    Route::put('/workout-templates/{templateId}', [WorkoutTemplateController::class, 'update']);
    Route::delete('/workout-templates/{templateId}', [WorkoutTemplateController::class, 'destroy']);
    Route::post('/workout-templates/{templateId}/duplicate', [WorkoutTemplateController::class, 'duplicate']);
    Route::get('/training-programs', [TrainingProgramController::class, 'index']);
    Route::post('/training-programs', [TrainingProgramController::class, 'store']);
    Route::patch('/training-programs/{programId}', [TrainingProgramController::class, 'update']);
});
