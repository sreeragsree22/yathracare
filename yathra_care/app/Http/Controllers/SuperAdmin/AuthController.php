<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Auth;

class AuthController extends Controller
{
    public function register()
    {
        return view('superadmin_auth.register');
    }

    public function postRegister(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => [
                'required',
                'confirmed',
                function ($attribute, $value, $fail) {
                    if (strlen($value) < 12 || strlen($value) > 16) {
                        $fail('The password must be between 12 and 16 characters.');
                        return;
                    }
                    if (!preg_match('/[a-z]/', $value)) {
                        $fail('The password must contain at least one lowercase letter.');
                    }
                    if (!preg_match('/[A-Z]/', $value)) {
                        $fail('The password must contain at least one uppercase letter.');
                    }
                    if (!preg_match('/[0-9]/', $value)) {
                        $fail('The password must contain at least one number.');
                    }
                    if (!preg_match('/[!@#$%^&*(),.?":{}|<>]/', $value)) {
                        $fail('The password must contain at least one special symbol.');
                    }
                }
            ],
            'terms' => 'required|accepted',
        ]);

        $user = new User();
        $user->name = $request->name;
        $user->email = $request->email;
        $user->password = Hash::make($request->password);
        $user->is_superadmin = true;
        $user->save();

        Auth::login($user);

        return redirect()->route('dashboard')->with('success', 'Registration successful! Welcome to Yathra Care.');
    }

    public function login()
    {
        return view('superadmin_auth.login');
    }

    public function postLogin(Request $request)
    {
        $request->validate([
            'email' => 'required|string|email',
            'password' => 'required|string',
            'captcha' => 'required|string',
        ]);

        // Validate Captcha
        if (strtolower($request->captcha) !== session('captcha')) {
            return back()->withErrors(['captcha' => 'Invalid security verification captcha.'])->withInput();
        }

        if (Auth::attempt($request->only('email', 'password'), $request->boolean('remember'))) {
            $request->session()->regenerate();
            return redirect()->intended(route('dashboard'))->with('success', 'Logged in successfully!');
        }

        return back()->withErrors(['email' => 'The provided credentials do not match our records.'])->withInput();
    }

    public function getCaptcha()
    {
        $chars = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
        $code = '';
        for ($i = 0; $i < 6; $i++) {
            $code .= $chars[rand(0, strlen($chars) - 1)];
        }
        
        session(['captcha' => strtolower($code)]);
        
        $width = 150;
        $height = 45;
        $image = imagecreatetruecolor($width, $height);
        
        // Light gray background (#f8fafc)
        $bg = imagecolorallocate($image, 248, 250, 252);
        imagefill($image, 0, 0, $bg);
        
        $colors = [
            imagecolorallocate($image, 14, 165, 233), // Sky blue
            imagecolorallocate($image, 5, 150, 105),  // Emerald
            imagecolorallocate($image, 217, 119, 6),  // Amber
            imagecolorallocate($image, 225, 29, 72),  // Rose
            imagecolorallocate($image, 15, 23, 42),   // Slate
        ];
        
        // noise lines
        for ($i = 0; $i < 6; $i++) {
            imageline(
                $image, 
                rand(0, $width), rand(0, $height), 
                rand(0, $width), rand(0, $height), 
                $colors[rand(0, count($colors) - 1)]
            );
        }
        
        // noise pixels
        for ($i = 0; $i < 80; $i++) {
            imagesetpixel(
                $image, 
                rand(0, $width), rand(0, $height), 
                $colors[rand(0, count($colors) - 1)]
            );
        }
        
        // draw chars
        for ($i = 0; $i < strlen($code); $i++) {
            $char = $code[$i];
            $x = 15 + ($i * 20) + rand(-2, 2);
            $y = 12 + rand(-3, 3);
            $color = $colors[rand(0, count($colors) - 1)];
            
            // Render slightly bolder text
            imagestring($image, 5, $x, $y, $char, $color);
            imagestring($image, 5, $x + 1, $y, $char, $color);
            imagestring($image, 5, $x, $y + 1, $char, $color);
        }
        
        ob_start();
        imagepng($image);
        $image_data = ob_get_clean();
        imagedestroy($image);
        
        return response($image_data)->header('Content-Type', 'image/png');
    }

    

    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('login')->with('success', 'Logged out successfully!');
    }
}
