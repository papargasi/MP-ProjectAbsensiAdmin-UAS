<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\HostController;
use App\Http\Controllers\AbsenController;
use App\Http\Controllers\GmvController;
use App\Http\Controllers\DashboardController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
| Semua API route ini otomatis prefix /api dan sudah tanpa CSRF.
| Tidak perlu VerifyCsrfToken, aman untuk Flutter / Postman.
|--------------------------------------------------------------------------
*/

// CRUD HOST
Route::get('/hosts', [HostController::class, 'index']);
Route::post('/hosts', [HostController::class, 'store']);
Route::put('/hosts/{id}', [HostController::class, 'update']);
Route::delete('/hosts/{id}', [HostController::class, 'destroy']);

// CRUD ABSEN (Jika ada)
Route::get('/absens', [AbsenController::class, 'index']);
Route::post('/absens', [AbsenController::class, 'store']);
Route::put('/absens/{id}', [AbsenController::class, 'update']);
Route::delete('/absens/{id}', [AbsenController::class, 'destroy']);

// CRUD GMV (Jika ada)
Route::get('/gmvs', [GmvController::class, 'index']);
Route::post('/gmvs', [GmvController::class, 'store']);
Route::put('/gmvs/{id}', [GmvController::class, 'update']);
Route::delete('/gmvs/{id}', [GmvController::class, 'destroy']);

// Dashboard (READ only)
Route::get('/dashboard', [DashboardController::class, 'getData']);

