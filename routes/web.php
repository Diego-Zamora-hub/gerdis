<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('home');
});

Route::get('/a', function () {
    return view('administrador');
});

Route::get('/p', function () {
    return view('portero');
});

Route::get('/portero', function () {
    return view('login/login_portero');
});

Route::get('/administrador', function () {
    return view('login/login_administrador');
});
