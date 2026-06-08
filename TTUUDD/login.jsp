<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Unknown Dish - Login</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>

    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600&family=Outfit:wght@400;600;700&display=swap" rel="stylesheet">

    <script src="https://cdn.tailwindcss.com"></script>

    <script>
        tailwind.config = {
            theme: {
                extend: {
                    fontFamily: {
                        sans: ['Inter', 'sans-serif'],
                        heading: ['Outfit', 'sans-serif']
                    },

                    colors: {
                        dark: {
                            900: '#070b14',
                            800: '#0b1220',
                            700: '#121c31'
                        },

                        emerald: {
                            500: '#10b981',
                            400: '#34d399'
                        },

                        amber: {
                            500: '#f59e0b',
                            400: '#fbbf24'
                        },

                        crimson: {
                            500: '#ef4444',
                            400: '#f87171'
                        }
                    }
                }
            }
        }
    </script>

    <style>

        body {
            background-color: #0b1220;
            color: #e8eefc;
            overflow: hidden;
        }

        /* FULLSCREEN BACKGROUND */
        .bg-image {
            position: fixed;
            inset: 0;
            z-index: -2;
            overflow: hidden;
        }

        .bg-image img {
            width: 110%;
            height: 110%;
            object-fit: cover;

            animation: bgMove 25s ease-in-out infinite alternate;

            filter: brightness(0.45) blur(2px);
        }

        /* DARK OVERLAY */
        .bg-overlay {
            position: fixed;
            inset: 0;
            background: rgba(0,0,0,0.55);
            z-index: -1;
        }

        /* ANIMATED MOVEMENT */
        @keyframes bgMove {

            0% {
                transform:
                scale(1.1)
                translateX(0px)
                translateY(0px);
            }

            25% {
                transform:
                scale(1.15)
                translateX(-30px)
                translateY(-10px);
            }

            50% {
                transform:
                scale(1.2)
                translateX(20px)
                translateY(10px);
            }

            75% {
                transform:
                scale(1.15)
                translateX(-15px)
                translateY(20px);
            }

            100% {
                transform:
                scale(1.1)
                translateX(30px)
                translateY(-10px);
            }
        }
@keyframes pulse-glow {
0%, 100% {
    text-shadow: 0 0 5px rgba(255, 255, 255, 0.4); 
    transform: scale(1);
}
50% {
    text-shadow: 0 0 15px #00ffcc, 0 0 25px #00ffcc; 
    transform: scale(1.02);
}
}
        /* GLASS CARD */
        .glass-panel {
            background: rgba(18, 28, 49, 0.55);

            backdrop-filter: blur(18px);

            border: 1px solid rgba(255,255,255,0.08);

            box-shadow:
            0 10px 40px rgba(0,0,0,0.45);
        }

        /* INPUTS */
        .input-dark {
            background: rgba(0,0,0,0.25);

            border: 1px solid rgba(255,255,255,0.12);

            color: white;

            transition: all 0.25s ease;
        }

        .input-dark:focus {

            border-color: #6dd3ff;

            box-shadow:
            0 0 0 3px rgba(109,211,255,0.18);

            outline: none;
        }

        /* BUTTON */
        .btn-gradient {

            background:
            linear-gradient(
            135deg,
            rgba(109,211,255,0.95),
            rgba(155,123,255,0.95)
            );

            color: #071018;

            transition:
            transform 0.2s ease,
            filter 0.2s ease;
        }

        .btn-gradient:hover {

            transform: translateY(-2px);

            filter: brightness(1.08);
        }

    </style>

</head>

<body class="min-h-screen flex text-gray-100 font-sans">

    <!-- FULLSCREEN ANIMATED BACKGROUND -->
    <div class="bg-image">
        <img
            src="https://meyers.com/wp-content/uploads/2024/03/shutterstock_365428220-_1_.webp"
            alt="Background">
    </div>

    <!-- DARK OVERLAY -->
    <div class="bg-overlay"></div>


    <!-- LEFT SECTION -->
    <div class="hidden lg:flex lg:w-1/2 relative items-center justify-center overflow-hidden">

        <div class="relative z-10 p-12 max-w-xl">

            <h1 class="font-heading text-6xl font-bold mb-6 leading-tight text-white tracking-tight">

                UNKNOWN

                <br/>

                <span class="text-transparent bg-clip-text bg-gradient-to-r from-[#6dd3ff] to-[#9b7bff]">

                    DISH

                </span>

            </h1>

            <p class="text-xl text-gray-300 leading-relaxed">

                It analyzes your food labels using rule-based logic to uncover hidden additives, allergens, and dietary risks.

                Personalize your health journey today.

            </p>

        </div>

    </div>


    <!-- RIGHT SECTION -->
    <div class="w-full lg:w-1/2 flex flex-col items-center justify-center p-8">

        <div class="w-full max-w-md glass-panel p-8 sm:p-10 rounded-3xl">

            <!-- HEADING -->
            <div class="text-center mb-8">

                <h2 class="font-heading text-4xl font-bold text-white mb-2" id="login-title" style="font-size: 28px; font-weight: 700; color: #ffffff; text-align: center; margin-bottom: 8px; animation: pulse-glow 2s ease-in-out infinite;">

                    Ready to scan?

                </h2>

                <p class="text-gray-400">

                    Sign in to access your Health Book

                </p>

            </div>


            <!-- ERROR MESSAGE -->
            <% if (request.getAttribute("error") != null) { %>

                <div class="mb-6 p-4 rounded-lg bg-crimson-500/10 border border-crimson-500/30 text-crimson-400 text-sm">

                    <%= request.getAttribute("error") %>

                </div>

            <% } %>


            <!-- SUCCESS MESSAGE -->
            <% if (request.getAttribute("message") != null) { %>

                <div class="mb-6 p-4 rounded-lg bg-emerald-500/10 border border-emerald-500/30 text-emerald-400 text-sm">

                    <%= request.getAttribute("message") %>

                </div>

            <% } %>


            <!-- LOGIN FORM -->
            <form method="post"
                  action="<%= request.getContextPath() %>/login"
                  class="space-y-6">

                <!-- EMAIL -->
                <div>

                    <label for="email"
                           class="block text-sm font-medium text-gray-300 mb-2">

                        Email Address

                    </label>

                    <input
                        id="email"
                        name="email"
                        type="email"
                        autocomplete="username"
                        required

                        class="input-dark w-full px-4 py-3 rounded-xl">

                </div>


                <!-- PASSWORD -->
                <div>

                    <label for="password"
                           class="block text-sm font-medium text-gray-300 mb-2">

                        Password

                    </label>

                    <input
                        id="password"
                        name="password"
                        type="password"
                        autocomplete="current-password"
                        required

                        class="input-dark w-full px-4 py-3 rounded-xl">

                </div>


                <!-- BUTTONS -->
                <div class="pt-2 flex flex-col space-y-4">

                    <button
                        type="submit"

                        class="w-full btn-gradient py-3.5 rounded-xl font-bold text-sm tracking-wide">

                        Sign In

                    </button>


                    <a href="<%= request.getContextPath() %>/register.jsp"

                    class="w-full text-center py-3.5 rounded-xl border border-white/10 text-gray-300 hover:bg-white/5 transition-colors text-sm font-medium">

                        Create an account

                    </a>

                </div>

            </form>

            <script>
            (function() {
                var RE_EMAIL = /^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$/;
                document.querySelector('form').addEventListener('submit', function(e) {
                    var email = document.getElementById('email').value.trim();
                    var pwd   = document.getElementById('password').value;
                    if (!RE_EMAIL.test(email)) {
                        e.preventDefault();
                        document.getElementById('email').focus();
                        document.getElementById('email').setCustomValidity('Please enter a valid email address');
                        document.getElementById('email').reportValidity();
                        return;
                    } else { document.getElementById('email').setCustomValidity(''); }
                    if (pwd.length < 6 || !/[a-z]/.test(pwd) || !/[A-Z]/.test(pwd) || !/@/.test(pwd)) {
                        e.preventDefault();
                        document.getElementById('password').focus();
                        document.getElementById('password').setCustomValidity('Password needs uppercase, lowercase and @');
                        document.getElementById('password').reportValidity();
                        return;
                    } else { document.getElementById('password').setCustomValidity(''); }
                });
                // Clear custom validity on input so user can retype
                ['email','password'].forEach(function(id) {
                    document.getElementById(id).addEventListener('input', function() {
                        this.setCustomValidity('');
                    });
                });
            })();
            </script>


            <!-- FOOTER -->
            <p class="mt-8 text-center text-xs text-gray-500">

                Educational demo: passwords are stored plainly for simplicity.

            </p>

        </div>

    </div>

</body>
</html>