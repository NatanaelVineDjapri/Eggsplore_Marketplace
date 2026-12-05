<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\SearchController;
use App\Http\Controllers\MessageController;
use App\Http\Controllers\ShopController;
use App\Http\Controllers\LikeController;
use App\Http\Controllers\BalanceController;
use App\Http\Controllers\CartController;
use App\Http\Controllers\CheckoutController;
use App\Http\Controllers\OrderController;

Route::post('register', [AuthController::class, 'register']);
Route::get('users', [AuthController::class, 'allUsers']);
Route::post('login', [AuthController::class, 'login']);
Route::post('verify-user', [AuthController::class, 'verifyUser']);
Route::put('change-password', [AuthController::class, 'changePassword']);

Route::middleware('auth:sanctum')->group(function() {

    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'getAuthenticatedUser']);
    Route::put('/user/profile', [AuthController::class, 'updateProfile']);
    Route::get('/user/shop', [ShopController::class, 'getUserShop']);
    Route::get('/user/liked-products', [LikeController::class, 'likedProducts']);

    Route::get('/products', [ProductController::class,'index']);
    Route::get('/my-products', [ProductController::class, 'myProducts']);

    Route::get('/products/trending', [ProductController::class, 'trending']);
    Route::get('/products/random', [ProductController::class, 'randomProducts']);

    Route::get('/products/{id}', [ProductController::class,'showProduct']);
    Route::post('/products', [ProductController::class,'addProduct']);
    Route::post('/products/{id}', [ProductController::class,'updateProduct']);
    Route::delete('/products/{id}', [ProductController::class,'deleteProduct']);
    Route::post('/products/{id}/rate', [ProductController::class,'rateProduct']);
    Route::post('/products/{id}/like', [LikeController::class, 'toggleLike']);
    Route::get('/products/{product}/reviews', [ProductController::class, 'productReviews']);

    Route::get('/shops', [ShopController::class, 'index']);
    Route::get('/shops/{id}', [ShopController::class, 'showShop']);
    Route::post('/shops', [ShopController::class, 'makeShop']);
    Route::put('/shops/{id}', [ShopController::class, 'updateShop']);
    Route::get('/shops/{id}/products', [ProductController::class, 'shopProducts']);

    Route::post('/topup', [BalanceController::class, 'topUp']);
    Route::post('/reduce', [BalanceController::class, 'reduce']);

    Route::get('/cart', [CartController::class, 'showCart']);
    Route::post('/cart', [CartController::class, 'addCart']);
    Route::put('/cart/{itemId}', [CartController::class, 'updateCart']);
    Route::delete('/cart/{itemId}', [CartController::class, 'removeCart']);

    Route::post('/orders', [CheckoutController::class, 'store']);
    Route::get('/orders', [OrderController::class, 'index']);
    Route::get('/orders/summary', [OrderController::class, 'summary']);
    Route::get('/orders/{id}', [OrderController::class, 'show']);
    Route::post('/orders/{id}/cancel', [OrderController::class, 'cancel']);
    Route::post('/orders/{id}/receive', [OrderController::class, 'receive']);
    Route::post('/orders/{id}/advance', [OrderController::class, 'advance']);
    Route::post('/order-items/{id}/review', [OrderController::class, 'review']);

    Route::get('/search', [SearchController::class, 'search']);

    Route::get('/messages/inbox', [MessageController::class, 'inbox']);
    Route::get('/messages/{user}', [MessageController::class, 'index']);
    Route::post('/messages/{user}', [MessageController::class, 'store']);
    Route::delete('/messages/{user}/{message}', [MessageController::class, 'destroy']);
});