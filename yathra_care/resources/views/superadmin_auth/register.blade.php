<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Superadmin Register - Yathra Care</title>
    
    <!-- Google Fonts: Plus Jakarta Sans for modern layout -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- Bootstrap Icons for UI vector icon set -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">

    <style>
        :root {
            --bg-primary: #f8fafc;
            --bg-secondary: #ffffff;
            --color-blue: #0ea5e9;
            --color-blue-glow: rgba(14, 165, 233, 0.1);
            --color-amber: #d97706;
            --color-amber-glow: rgba(217, 119, 6, 0.08);
            --color-emerald: #059669;
            --color-emerald-glow: rgba(5, 150, 105, 0.08);
            --color-rose: #e11d48;
            --text-main: #0f172a;
            --text-muted: #475569;
            --card-border: rgba(226, 232, 240, 0.8);
            --input-border: #cbd5e1;
            --input-border-focus: #0ea5e9;
            --font-family: 'Plus Jakarta Sans', sans-serif;
            --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: var(--font-family);
            background-color: var(--bg-primary);
            color: var(--text-main);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow-x: hidden;
        }

        .page-container {
            display: grid;
            grid-template-columns: 1.25fr 1fr;
            width: 100%;
            min-height: 100vh;
            position: relative;
        }

        /* Brand / Visual Section (Left) - Pure Full-bleed Image */
        .brand-section {
            position: relative;
            background-image: url('{{ asset('assets/images/service_center_showcase.png') }}');
            background-size: cover;
            background-position: center;
            border-right: 1px solid #e2e8f0;
        }

        /* Form Section (Right) */
        .form-section {
            background-color: var(--bg-secondary);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 3rem;
            position: relative;
        }

        .form-wrapper {
            width: 100%;
            max-width: 400px;
            animation: fadeIn 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        }

        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(12px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        /* Brand Header inside Form Pane */
        .brand-header {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            margin-bottom: 2rem;
        }

        .brand-logo-container {
            width: 42px;
            height: 42px;
            background: linear-gradient(135deg, var(--color-blue), var(--color-emerald));
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 8px 20px rgba(14, 165, 233, 0.2);
        }

        .brand-logo-container svg {
            width: 22px;
            height: 22px;
            fill: white;
        }

        .brand-name {
            font-size: 1.35rem;
            font-weight: 800;
            letter-spacing: -0.025em;
            color: #0f172a;
        }

        .form-header {
            margin-bottom: 2.25rem;
        }

        .form-title {
            font-size: 1.75rem;
            font-weight: 700;
            letter-spacing: -0.025em;
            margin-bottom: 0.5rem;
            color: var(--text-main);
        }

        .form-subtitle {
            color: var(--text-muted);
            font-size: 0.92rem;
            line-height: 1.4;
        }

        .form-subtitle a {
            color: var(--color-blue);
            text-decoration: none;
            font-weight: 600;
            transition: var(--transition);
        }

        .form-subtitle a:hover {
            color: #0284c7;
            text-decoration: underline;
        }

        /* Error Banner */
        .error-banner {
            background-color: rgba(225, 29, 72, 0.06);
            border: 1px solid rgba(225, 29, 72, 0.15);
            border-radius: 12px;
            padding: 0.875rem 1rem;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: flex-start;
            gap: 0.75rem;
            color: #be123c;
            font-size: 0.85rem;
            animation: shake 0.4s ease;
        }

        .error-banner i {
            color: var(--color-rose);
            font-size: 1.15rem;
            margin-top: 0.05rem;
        }

        .error-list {
            list-style: none;
            line-height: 1.4;
        }

        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            20%, 60% { transform: translateX(-4px); }
            40%, 80% { transform: translateX(4px); }
        }

        /* Styled Input Groups */
        .input-group {
            position: relative;
            margin-bottom: 1.25rem;
        }

        .input-group i.input-icon {
            position: absolute;
            left: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: #64748b;
            font-size: 1.1rem;
            transition: var(--transition);
            pointer-events: none;
        }

        .form-control {
            width: 100%;
            padding: 1rem 1rem 1rem 2.75rem;
            background-color: #f8fafc;
            border: 1px solid var(--input-border);
            border-radius: 12px;
            color: var(--text-main);
            font-size: 0.95rem;
            font-family: inherit;
            transition: var(--transition);
            outline: none;
        }

        .form-control::placeholder {
            color: #94a3b8;
            opacity: 0.85;
        }

        .form-control:focus {
            border-color: var(--input-border-focus);
            box-shadow: 0 0 0 4px rgba(14, 165, 233, 0.12);
            background-color: #ffffff;
            color: #000000;
        }

        .form-control:focus + i.input-icon {
            color: var(--color-blue);
        }

        /* Password visibility toggle button */
        .password-toggle {
            position: absolute;
            right: 1rem;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            color: #64748b;
            cursor: pointer;
            font-size: 1.1rem;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: var(--transition);
            padding: 0.25rem;
        }

        .password-toggle:hover {
            color: var(--text-main);
        }

        /* Password Hint */
        .password-hint {
            font-size: 0.75rem;
            color: var(--text-muted);
            margin-top: -0.75rem;
            margin-bottom: 1.25rem;
            padding-left: 0.25rem;
            display: flex;
            align-items: center;
            gap: 0.35rem;
        }

        /* Checkbox & Forgot Password Row */
        .form-meta {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 2rem;
            font-size: 0.875rem;
        }

        .checkbox-container {
            display: flex;
            align-items: flex-start;
            gap: 0.65rem;
            cursor: pointer;
            user-select: none;
            color: var(--text-muted);
            line-height: 1.4;
        }

        .checkbox-container input {
            display: none;
        }

        .custom-checkbox {
            width: 18px;
            height: 18px;
            border: 1px solid var(--input-border);
            border-radius: 6px;
            background-color: #f8fafc;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: var(--transition);
            margin-top: 0.1rem;
            flex-shrink: 0;
        }

        .checkbox-container:hover .custom-checkbox {
            border-color: var(--color-blue);
        }

        .checkbox-container input:checked + .custom-checkbox {
            background-color: var(--color-blue);
            border-color: var(--color-blue);
            color: white;
        }

        .custom-checkbox i {
            font-size: 0.7rem;
            transform: scale(0);
            transition: var(--transition);
        }

        .checkbox-container input:checked + .custom-checkbox i {
            transform: scale(1);
        }

        .terms-link {
            color: var(--color-blue);
            text-decoration: none;
            font-weight: 600;
        }

        .terms-link:hover {
            text-decoration: underline;
        }

        /* Premium Button */
        .btn-submit {
            width: 100%;
            padding: 1rem;
            border: none;
            border-radius: 12px;
            background: linear-gradient(135deg, var(--color-blue), #0284c7);
            color: white;
            font-size: 0.975rem;
            font-weight: 600;
            font-family: inherit;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            transition: var(--transition);
            box-shadow: 0 4px 20px rgba(14, 165, 233, 0.25);
        }

        .btn-submit:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(14, 165, 233, 0.35);
            background: linear-gradient(135deg, #0284c7, #0369a1);
        }

        .btn-submit:active {
            transform: translateY(0);
        }

        .btn-submit i {
            font-size: 1.1rem;
            transition: var(--transition);
        }

        .btn-submit:hover i {
            transform: translateX(4px);
        }

        /* Responsive Breakpoints */
        @media (max-width: 1100px) {
            .page-container {
                grid-template-columns: 1fr;
            }

            .brand-section {
                display: none; /* Hide visual pane on mobile/small layouts */
            }

            body {
                background-color: var(--bg-primary);
                padding: 1.5rem;
            }

            .form-section {
                padding: 1.5rem;
            }

            .form-wrapper {
                background: #ffffff;
                border: 1px solid rgba(226, 232, 240, 0.8);
                padding: 2.5rem 2rem;
                border-radius: 24px;
                box-shadow: 0 20px 40px rgba(15, 23, 42, 0.05);
            }
        }

        @media (max-width: 480px) {
            .form-wrapper {
                padding: 1.75rem 1.25rem;
                border-radius: 16px;
            }
            .form-title {
                font-size: 1.6rem;
            }
        }
    </style>
</head>
<body>

    <div class="page-container">
        
        <!-- Left Side: Pure Full-bleed Travel Services Illustration -->
        <section class="brand-section"></section>

        <!-- Right Side: Register Form -->
        <main class="form-section">
            <div class="form-wrapper">
                
                <!-- Brand Header -->
                <div class="brand-header">
                    <div class="brand-logo-container">
                        <svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                            <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
                            <path d="M9 10h6m-3-3v6" stroke="white" stroke-width="2" stroke-linecap="round"/>
                        </svg>
                    </div>
                    <h1 class="brand-name">Yathra Care</h1>
                </div>

                <div class="form-header">
                    <h2 class="form-title">Create account</h2>
                    <p class="form-subtitle">
                        Already have a manager account? 
                        <a href="{{ Route::has('login') ? route('login') : '#' }}">Sign in</a>
                    </p>
                </div>

                <!-- Laravel Error Banner Display -->
                @if ($errors->any())
                    <div class="error-banner">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <ul class="error-list">
                            @foreach ($errors->all() as $error)
                                <li>{{ $error }}</li>
                            @endforeach
                        </ul>
                    </div>
                @endif

                <form method="POST" action="{{ route('register') }}">
                    @csrf

                    <!-- Full Name Input -->
                    <div class="input-group">
                        <input 
                            type="text" 
                            id="name" 
                            name="name" 
                            class="form-control" 
                            placeholder="Full name" 
                            value="{{ old('name') }}" 
                            required 
                            autofocus
                        >
                        <i class="bi bi-person input-icon"></i>
                    </div>

                    <!-- Email Input -->
                    <div class="input-group">
                        <input 
                            type="email" 
                            id="email" 
                            name="email" 
                            class="form-control" 
                            placeholder="Email address" 
                            value="{{ old('email') }}" 
                            required
                        >
                        <i class="bi bi-envelope input-icon"></i>
                    </div>

                    <!-- Password Input -->
                    <div class="input-group">
                        <input 
                            type="password" 
                            id="password" 
                            name="password" 
                            class="form-control" 
                            placeholder="Password" 
                            required
                        >
                        <i class="bi bi-lock input-icon"></i>
                        <button type="button" class="password-toggle" id="passwordToggleBtn" aria-label="Toggle password visibility">
                            <i class="bi bi-eye" id="passwordEyeIcon"></i>
                        </button>
                    </div>

                    <!-- Password strength helper hint -->
                    <div class="password-hint">
                        <i class="bi bi-info-circle"></i>
                        <span>Must be 12-16 characters with capital letters, numbers, and symbols</span>
                    </div>

                    <!-- Password Confirmation Input -->
                    <div class="input-group">
                        <input 
                            type="password" 
                            id="password_confirmation" 
                            name="password_confirmation" 
                            class="form-control" 
                            placeholder="Confirm password" 
                            required
                        >
                        <i class="bi bi-shield-lock input-icon"></i>
                        <button type="button" class="password-toggle" id="confirmPasswordToggleBtn" aria-label="Toggle password confirmation visibility">
                            <i class="bi bi-eye" id="confirmPasswordEyeIcon"></i>
                        </button>
                    </div>

                    <!-- Terms agreement checkbox -->
                    <div class="form-meta">
                        <label class="checkbox-container">
                            <input type="checkbox" name="terms" id="terms" required>
                            <div class="custom-checkbox">
                                <i class="bi bi-check-lg"></i>
                            </div>
                            <span>I agree to the <a href="#" class="terms-link">Terms of Service</a> and <a href="#" class="terms-link">Privacy Policy</a></span>
                        </label>
                    </div>

                    <!-- Submit Button -->
                    <button type="submit" class="btn-submit">
                        <span>Get Started</span>
                        <i class="bi bi-arrow-right-short"></i>
                    </button>

                </form>

            </div>
        </main>

    </div>

    <!-- Password visibility toggle script -->
    <script>
        // Primary Password Toggle
        const passwordInput = document.getElementById('password');
        const toggleBtn = document.getElementById('passwordToggleBtn');
        const eyeIcon = document.getElementById('passwordEyeIcon');

        toggleBtn.addEventListener('click', function () {
            const isPassword = passwordInput.getAttribute('type') === 'password';
            passwordInput.setAttribute('type', isPassword ? 'text' : 'password');
            if (isPassword) {
                eyeIcon.classList.remove('bi-eye');
                eyeIcon.classList.add('bi-eye-slash');
            } else {
                eyeIcon.classList.remove('bi-eye-slash');
                eyeIcon.classList.add('bi-eye');
            }
        });

        // Confirm Password Toggle
        const confirmPasswordInput = document.getElementById('password_confirmation');
        const confirmToggleBtn = document.getElementById('confirmPasswordToggleBtn');
        const confirmEyeIcon = document.getElementById('confirmPasswordEyeIcon');

        confirmToggleBtn.addEventListener('click', function () {
            const isPassword = confirmPasswordInput.getAttribute('type') === 'password';
            confirmPasswordInput.setAttribute('type', isPassword ? 'text' : 'password');
            if (isPassword) {
                confirmEyeIcon.classList.remove('bi-eye');
                confirmEyeIcon.classList.add('bi-eye-slash');
            } else {
                confirmEyeIcon.classList.remove('bi-eye-slash');
                confirmEyeIcon.classList.add('bi-eye');
            }
        });
    </script>
</body>
</html>
