<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Unknown Dish - Register</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600&family=Outfit:wght@400;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    fontFamily: { sans: ['Inter', 'sans-serif'], heading: ['Outfit', 'sans-serif'] },
                    colors: {
                        dark: { 900: '#070b14', 800: '#0b1220', 700: '#121c31', border: 'rgba(255,255,255,0.08)' },
                        emerald: { 500: '#10b981', 400: '#34d399' },
                        amber: { 500: '#f59e0b', 400: '#fbbf24' },
                        crimson: { 500: '#ef4444', 400: '#f87171' }
                    }
                }
            }
        }
    </script>
    <style>
        body { background-color: #0b1220; color: #e8eefc; }
        .glass-panel { background: rgba(18, 28, 49, 0.6); backdrop-filter: blur(12px); border: 1px solid rgba(255,255,255,0.08); }
        .input-dark { background: rgba(0,0,0,0.25); border: 1px solid rgba(255,255,255,0.12); color: white; transition: all 0.2s; }
        .input-dark:focus { border-color: #6dd3ff; box-shadow: 0 0 0 2px rgba(109,211,255,0.2); outline: none; }
        .btn-gradient { background: linear-gradient(135deg, rgba(109,211,255,0.95), rgba(155,123,255,0.95)); color: #071018; transition: transform 0.2s, filter 0.2s; }
        .btn-gradient:hover { transform: translateY(-1px); filter: brightness(1.1); }
        .btn-secondary { background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.14); color: white; transition: all 0.2s; }
        .btn-secondary:hover { background: rgba(255,255,255,0.1); }
        
        .step { display: none; animation: fadeIn 0.4s ease-out forwards; }
        .step.active { display: block; }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }
        
        .strength-bar { height: 4px; border-radius: 2px; transition: all 0.3s ease; width: 0%; }
        .strength-0 { width: 0%; background-color: #374151; }
        .strength-1 { width: 33%; background-color: #ef4444; }
        .strength-2 { width: 66%; background-color: #f59e0b; }
        .strength-3 { width: 100%; background-color: #10b981; }
        .field-hint { font-size: 0.7rem; margin-top: 4px; min-height: 16px; transition: color 0.2s; }
        .hint-ok  { color: #10b981; }
        .hint-err { color: #f87171; }
        .hint-dim { color: #6b7280; }
        .input-dark.invalid { border-color: #ef4444 !important; box-shadow: 0 0 0 2px rgba(239,68,68,0.2) !important; }
        .input-dark.valid   { border-color: #10b981 !important; box-shadow: 0 0 0 2px rgba(16,185,129,0.15) !important; }
        
        /* Custom scrollbar for textareas */
        textarea::-webkit-scrollbar { width: 8px; }
        textarea::-webkit-scrollbar-track { background: rgba(0,0,0,0.2); border-radius: 4px; }
        textarea::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.2); border-radius: 4px; }
    </style>
</head>
<body class="min-h-screen flex text-gray-100 font-sans">
    
    <!-- Left Side: Image & Mission -->
    <div class="hidden lg:flex lg:w-1/2 relative bg-dark-900 items-center justify-center overflow-hidden">
        <div class="absolute inset-0 z-0">
            <img src="https://images.unsplash.com/photo-1546069901-ba9599a7e63c?ixlib=rb-4.0.3&auto=format&fit=crop&w=1920&q=80" alt="Fresh Ingredients" class="w-full h-full object-cover opacity-100 scale-105 " />
            <div class="absolute inset-0 bg-gradient-to-r from-dark-900/80 to-dark-800/90"></div>
        </div>
        <div class="relative z-10 p-12 max-w-xl">
            <h1 class="font-heading text-5xl font-bold mb-6 text-white tracking-tight">Your health,<br/><span class="text-transparent bg-clip-text bg-gradient-to-r from-[#10b981] to-[#6dd3ff]">your rules.</span></h1>
            <p class="text-lg text-gray-300 leading-relaxed">
                Create your health persona. We'll cross-reference every ingredient you scan against your unique dietary restrictions and allergies.
            </p>
        </div>
    </div>

    <!-- Right Side: Register Form -->
    <div class="w-full lg:w-1/2 flex flex-col items-center justify-center p-6 sm:p-10 bg-dark-800 overflow-y-auto max-h-screen">
        <div class="w-full max-w-lg glass-panel p-8 sm:p-10 rounded-2xl shadow-2xl my-auto">
            
            <!-- Progress Indicator -->
            <div class="mb-8">
                <div class="flex justify-between items-center mb-2">
                    <span class="text-xs font-semibold text-gray-400 uppercase tracking-wider" id="step-title">Step 1: Account</span>
                    <span class="text-xs font-semibold text-emerald-400" id="step-counter">1 / 3</span>
                </div>
                <div class="w-full bg-dark-700 h-1.5 rounded-full overflow-hidden">
                    <div id="progress-bar" class="bg-gradient-to-r from-[#6dd3ff] to-[#10b981] h-full transition-all duration-300" style="width: 33%;"></div>
                </div>
            </div>

            <% if (request.getAttribute("error") != null) { %>
                <div class="mb-6 p-4 rounded-lg bg-crimson-500/10 border border-crimson-500/30 text-crimson-400 text-sm">
                    <%= request.getAttribute("error") %>
                </div>
            <% } %>

            <form id="regForm" method="post" action="<%= request.getContextPath() %>/register" class="space-y-6">
                
                <!-- Step 1: Account -->
                <div class="step active" id="step1">
                    <h2 class="font-heading text-2xl font-bold text-white mb-6">Basic Information</h2>
                    <div class="grid grid-cols-2 gap-4 mb-4">
                        <div>
                            <label for="firstName" class="block text-sm font-medium text-gray-300 mb-1">First name</label>
                            <input id="firstName" name="firstName" type="text" autocomplete="given-name"
                                   pattern="[A-Za-z0-9_]+"
                                   title="Letters, numbers and underscores only"
                                   required class="input-dark w-full px-4 py-2.5 rounded-xl">
                            <p class="field-hint hint-dim" id="hint-firstName">Letters, numbers, underscores only</p>
                        </div>
                        <div>
                            <label for="lastName" class="block text-sm font-medium text-gray-300 mb-1">Last name</label>
                            <input id="lastName" name="lastName" type="text" autocomplete="family-name"
                                   pattern="[A-Za-z0-9_]+"
                                   title="Letters, numbers and underscores only"
                                   required class="input-dark w-full px-4 py-2.5 rounded-xl">
                            <p class="field-hint hint-dim" id="hint-lastName">Letters, numbers, underscores only</p>
                        </div>
                    </div>
                    <div class="mb-4">
                        <label for="email" class="block text-sm font-medium text-gray-300 mb-1">Email</label>
                        <input id="email" name="email" type="email" autocomplete="email" required
                               class="input-dark w-full px-4 py-2.5 rounded-xl">
                        <p class="field-hint hint-dim" id="hint-email">Must be a valid email address</p>
                    </div>
                    <div class="mb-4">
                        <label for="phone" class="block text-sm font-medium text-gray-300 mb-1">Phone <span class="text-gray-500 font-normal">(optional)</span></label>
                        <input id="phone" name="phone" type="text" autocomplete="tel" maxlength="10"
                               class="input-dark w-full px-4 py-2.5 rounded-xl">
                        <p class="field-hint hint-dim" id="hint-phone">Exactly 10 digits if provided</p>
                    </div>
                    <div class="grid grid-cols-2 gap-4 mb-4">
                        <div>
                            <label for="password" class="block text-sm font-medium text-gray-300 mb-1">Password</label>
                            <input id="password" name="password" type="password" autocomplete="new-password"
                                   required class="input-dark w-full px-4 py-2.5 rounded-xl">
                            <div class="mt-2 flex items-center gap-2">
                                <div class="flex-1 bg-dark-700 h-1 rounded-full"><div id="pwd-meter" class="strength-bar"></div></div>
                                <span id="pwd-label" class="text-[10px] text-gray-500 uppercase font-bold w-12 text-right">None</span>
                            </div>
                            <p class="field-hint hint-dim" id="hint-password">Needs: uppercase, lowercase, @</p>
                        </div>
                        <div>
                            <label for="confirmPassword" class="block text-sm font-medium text-gray-300 mb-1">Confirm password</label>
                            <input id="confirmPassword" name="confirmPassword" type="password" autocomplete="new-password"
                                   required class="input-dark w-full px-4 py-2.5 rounded-xl">
                            <p class="field-hint hint-dim" id="hint-confirm">&nbsp;</p>
                        </div>
                    </div>
                    <div class="mt-8 flex gap-3">
                        <a href="<%= request.getContextPath() %>/login.jsp" class="flex-1 text-center btn-secondary py-3 rounded-xl font-medium text-sm">Cancel</a>
                        <button type="button" onclick="nextStep(1, 2)" class="flex-1 btn-gradient py-3 rounded-xl font-bold text-sm text-dark-900">Next Step &rarr;</button>
                    </div>
                </div>

                <!-- Step 2: Vital Stats -->
                <div class="step" id="step2">
                    <h2 class="font-heading text-2xl font-bold text-white mb-6">Vital Statistics</h2>
                    <div class="grid grid-cols-2 gap-4 mb-4">
                        <div>
                            <label for="age" class="block text-sm font-medium text-gray-300 mb-1">Age</label>
                            <input id="age" name="age" type="number" min="0" max="130" step="1" class="input-dark w-full px-4 py-2.5 rounded-xl">
                        </div>
                        <div>
                            <label for="gender" class="block text-sm font-medium text-gray-300 mb-1">Gender</label>
                            <select id="gender" name="gender" class="input-dark w-full px-4 py-2.5 rounded-xl appearance-none">
                                <option value="" selected>Prefer not to say</option>
                                <option value="female">Female</option>
                                <option value="male">Male</option>
                                <option value="nonbinary">Non-binary</option>
                                <option value="other">Other</option>
                            </select>
                        </div>
                    </div>
                    <div class="mt-8 flex gap-3">
                        <button type="button" onclick="prevStep(2, 1)" class="flex-1 btn-secondary py-3 rounded-xl font-medium text-sm">&larr; Back</button>
                        <button type="button" onclick="nextStep(2, 3)" class="flex-1 btn-gradient py-3 rounded-xl font-bold text-sm text-dark-900">Next Step &rarr;</button>
                    </div>
                </div>

                <!-- Step 3: Health Profile -->
                <div class="step" id="step3">
                    <h2 class="font-heading text-2xl font-bold text-white mb-6">Health Profile</h2>
                    <p class="text-xs text-emerald-400 mb-4 bg-emerald-500/10 p-2 rounded border border-emerald-500/20">
                        This data is stored locally in SQLite and powers your rule-based analysis.
                    </p>
                    
                    <div class="space-y-4">
                        <div>
                            <label for="allergies" class="block text-sm font-medium text-gray-300 mb-1">Allergies</label>
                            <textarea id="allergies" name="allergies" rows="2" placeholder="e.g. peanuts, milk" class="input-dark w-full px-4 py-2.5 rounded-xl text-sm"></textarea>
                        </div>
                        <div>
                            <label for="dietaryRestrictions" class="block text-sm font-medium text-gray-300 mb-1">Dietary Restrictions</label>
                            <textarea id="dietaryRestrictions" name="dietaryRestrictions" rows="2" placeholder="e.g. vegan, halal, low sodium" class="input-dark w-full px-4 py-2.5 rounded-xl text-sm"></textarea>
                        </div>
                        <div class="grid grid-cols-2 gap-4">
                            <div>
                                <label for="medicalConditions" class="block text-sm font-medium text-gray-300 mb-1">Medical Conditions</label>
                                <textarea id="medicalConditions" name="medicalConditions" rows="2" class="input-dark w-full px-4 py-2.5 rounded-xl text-sm"></textarea>
                            </div>
                            <div>
                                <label for="medications" class="block text-sm font-medium text-gray-300 mb-1">Medications</label>
                                <textarea id="medications" name="medications" rows="2" class="input-dark w-full px-4 py-2.5 rounded-xl text-sm"></textarea>
                            </div>
                        </div>
                        <div>
                            <label for="notes" class="block text-sm font-medium text-gray-300 mb-1">Additional Notes</label>
                            <textarea id="notes" name="notes" rows="2" class="input-dark w-full px-4 py-2.5 rounded-xl text-sm"></textarea>
                        </div>
                    </div>

                    <div class="mt-8 flex gap-3">
                        <button type="button" onclick="prevStep(3, 2)" class="flex-1 btn-secondary py-3 rounded-xl font-medium text-sm">&larr; Back</button>
                        <button type="submit" class="flex-1 btn-gradient py-3 rounded-xl font-bold text-sm text-dark-900">Complete Registration</button>
                    </div>
                </div>
            </form>
        </div>
    </div>

    <script>
        /* ====== Helpers ====== */
        function setHint(id, msg, type) { // type: 'ok' | 'err' | 'dim'
            const el = document.getElementById(id);
            if (!el) return;
            el.textContent = msg;
            el.className = 'field-hint hint-' + type;
        }
        function markField(el, ok) {
            el.classList.toggle('valid',   ok);
            el.classList.toggle('invalid', !ok);
        }

        /* ====== Patterns ====== */
        const RE_USERNAME = /^[A-Za-z0-9_]+$/;
        const RE_EMAIL    = /^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$/;
        const RE_PHONE    = /^\d{10}$/;

        function isValidPassword(v) {
            return v.length >= 6 && /[a-z]/.test(v) && /[A-Z]/.test(v) && /@/.test(v);
        }

        /* ====== Live feedback: firstName / lastName ====== */
        ['firstName', 'lastName'].forEach(function(id) {
            const el = document.getElementById(id);
            el.addEventListener('input', function() {
                const ok = el.value.trim() !== '' && RE_USERNAME.test(el.value);
                markField(el, ok);
                setHint('hint-' + id,
                    ok ? '\u2713 Looks good' : 'Letters, numbers and underscores only',
                    ok ? 'ok' : (el.value ? 'err' : 'dim'));
                el.setCustomValidity(ok ? '' : 'Letters, numbers and underscores only');
            });
        });

        /* ====== Live feedback: email ====== */
        const emailEl = document.getElementById('email');
        emailEl.addEventListener('input', function() {
            const ok = RE_EMAIL.test(emailEl.value.trim());
            markField(emailEl, ok);
            setHint('hint-email',
                ok ? '\u2713 Valid email' : 'Enter a valid email (e.g. user@example.com)',
                ok ? 'ok' : (emailEl.value ? 'err' : 'dim'));
            emailEl.setCustomValidity(ok ? '' : 'Please enter a valid email address');
        });

        /* ====== Live feedback: phone (optional) ====== */
        const phoneEl = document.getElementById('phone');
        phoneEl.addEventListener('input', function() {
            // strip non-digits silently
            phoneEl.value = phoneEl.value.replace(/\D/g, '').slice(0, 10);
            const v = phoneEl.value;
            if (v === '') {
                markField(phoneEl, false); phoneEl.classList.remove('valid','invalid');
                setHint('hint-phone', 'Exactly 10 digits if provided', 'dim');
                phoneEl.setCustomValidity('');
            } else if (RE_PHONE.test(v)) {
                markField(phoneEl, true);
                setHint('hint-phone', '\u2713 Valid phone number', 'ok');
                phoneEl.setCustomValidity('');
            } else {
                markField(phoneEl, false);
                setHint('hint-phone', v.length + ' / 10 digits entered', 'err');
                phoneEl.setCustomValidity('Phone number must be exactly 10 digits');
            }
        });

        /* ====== Password strength meter + live feedback ====== */
        const pwdEl   = document.getElementById('password');
        const meter   = document.getElementById('pwd-meter');
        const pwdLbl  = document.getElementById('pwd-label');
        const confEl  = document.getElementById('confirmPassword');

        function evaluatePassword() {
            const v = pwdEl.value;
            const hasLower = /[a-z]/.test(v);
            const hasUpper = /[A-Z]/.test(v);
            const hasAt    = /@/.test(v);
            const hasLen   = v.length >= 6;

            let strength = 0;
            if (v.length > 0) strength = 1;
            if (hasLen && (hasLower || hasUpper)) strength = 2;
            if (hasLen && hasLower && hasUpper && hasAt) strength = 3;

            meter.className = 'strength-bar strength-' + strength;
            const labels = ['None','Weak','Fair','Strong'];
            const colors = ['#6b7280','#ef4444','#f59e0b','#10b981'];
            pwdLbl.textContent = labels[strength];
            pwdLbl.style.color = colors[strength];

            const valid = (strength === 3);
            markField(pwdEl, valid);

            let hint = [];
            if (!hasLower) hint.push('lowercase');
            if (!hasUpper) hint.push('uppercase');
            if (!hasAt)    hint.push('@');
            if (!hasLen)   hint.push('min 6 chars');

            if (valid) {
                setHint('hint-password', '\u2713 Password is strong', 'ok');
                pwdEl.setCustomValidity('');
            } else if (v.length === 0) {
                setHint('hint-password', 'Needs: uppercase, lowercase, @', 'dim');
                pwdEl.setCustomValidity('Password must have uppercase, lowercase and @');
            } else {
                setHint('hint-password', 'Missing: ' + hint.join(', '), 'err');
                pwdEl.setCustomValidity('Password must have uppercase, lowercase and @');
            }

            // re-check confirm if user already typed it
            if (confEl.value) evaluateConfirm();
        }

        function evaluateConfirm() {
            const match = confEl.value === pwdEl.value && confEl.value !== '';
            markField(confEl, match);
            if (confEl.value === '') {
                setHint('hint-confirm', '\u00a0', 'dim');
                confEl.setCustomValidity('Please confirm your password');
            } else if (match) {
                setHint('hint-confirm', '\u2713 Passwords match', 'ok');
                confEl.setCustomValidity('');
            } else {
                setHint('hint-confirm', 'Passwords do not match', 'err');
                confEl.setCustomValidity('Passwords do not match');
            }
        }

        pwdEl.addEventListener('input', evaluatePassword);
        confEl.addEventListener('input', evaluateConfirm);

        /* ====== Step validation ====== */
        function validateStep(stepId) {
            const stepEl = document.getElementById('step' + stepId);
            let valid = true;
            let firstInvalid = null;

            if (stepId === 1) {
                // Trigger live validators to paint state
                ['firstName','lastName'].forEach(function(id) {
                    document.getElementById(id).dispatchEvent(new Event('input'));
                });
                emailEl.dispatchEvent(new Event('input'));
                if (phoneEl.value) phoneEl.dispatchEvent(new Event('input'));
                evaluatePassword();
                evaluateConfirm();
            }

            const fields = stepEl.querySelectorAll('input, select, textarea');
            fields.forEach(function(f) {
                if (!f.checkValidity()) {
                    valid = false;
                    if (!firstInvalid) firstInvalid = f;
                }
            });

            if (!valid && firstInvalid) {
                firstInvalid.focus();
                firstInvalid.reportValidity();
            }
            return valid;
        }

        function nextStep(current, next) {
            if (!validateStep(current)) return;
            document.getElementById('step' + current).classList.remove('active');
            document.getElementById('step' + next).classList.add('active');
            updateProgress(next);
        }

        function prevStep(current, prev) {
            document.getElementById('step' + current).classList.remove('active');
            document.getElementById('step' + prev).classList.add('active');
            updateProgress(prev);
        }

        function updateProgress(step) {
            const titles = ['Account', 'Vital Stats', 'Health Profile'];
            document.getElementById('step-title').textContent = 'Step ' + step + ': ' + titles[step-1];
            document.getElementById('step-counter').textContent = step + ' / 3';
            document.getElementById('progress-bar').style.width = (step * 33.33) + '%';
        }
    </script>
</body>
</html>
