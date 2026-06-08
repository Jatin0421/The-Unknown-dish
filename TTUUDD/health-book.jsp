<%@ page import="com.unknowndish.model.UserProfile" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    UserProfile profile = (UserProfile) request.getAttribute("profile");
    if (profile == null) {
        response.sendRedirect(request.getContextPath() + "/health-book");
        return;
    }
    String displayName = String.valueOf(session.getAttribute("displayName"));
    
    // Calculate active restrictions for the dashboard
    int activeRestrictions = 0;
    int allergyCount = 0;
    if (profile.getAllergies() != null && !profile.getAllergies().trim().isEmpty()) {
        allergyCount = profile.getAllergies().split("[,\\n]+").length;
    }
    if (profile.getDietaryRestrictions() != null && !profile.getDietaryRestrictions().trim().isEmpty()) {
        activeRestrictions = profile.getDietaryRestrictions().split("[,\\n]+").length;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Unknown Dish - Health Book</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600&family=Outfit:wght@400;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/@yaireo/tagify"></script>
    <script src="https://unpkg.com/@yaireo/tagify/dist/tagify.polyfills.min.js"></script>
    <link href="https://unpkg.com/@yaireo/tagify/dist/tagify.css" rel="stylesheet" type="text/css" />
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
        body { background-color: #070b14; color: #e8eefc; }
        .glass-panel { background: #0b1220; border: 1px solid rgba(255,255,255,0.08); box-shadow: 0 18px 50px rgba(0,0,0,0.45); }
        .input-dark { background: rgba(0,0,0,0.25); border: 1px solid rgba(255,255,255,0.12); color: white; transition: all 0.2s; }
        .input-dark:focus { border-color: #6dd3ff; box-shadow: 0 0 0 2px rgba(109,211,255,0.2); outline: none; }
        .btn-gradient { background: linear-gradient(135deg, rgba(109,211,255,0.95), rgba(155,123,255,0.95)); color: #071018; transition: transform 0.2s, filter 0.2s; }
        .btn-gradient:hover { transform: translateY(-1px); filter: brightness(1.1); }
        .btn-secondary { background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.14); color: white; transition: all 0.2s; }
        .btn-secondary:hover { background: rgba(255,255,255,0.1); }
        
        /* Tagify Customization for Dark Theme */
        .tagify {
            --tags-border-color: rgba(255,255,255,0.12);
            --tags-hover-border-color: #6dd3ff;
            --tags-focus-border-color: #6dd3ff;
            --tag-bg: rgba(16, 185, 129, 0.15); /* Emerald tint */
            --tag-hover: rgba(16, 185, 129, 0.25);
            --tag-text-color: #34d399;
            --tag-text-color--edit: white;
            --tag-pad: 0.3em 0.5em;
            --tag-inset-shadow-size: 1.1em;
            --tag-invalid-color: #ef4444;
            --tag-invalid-bg: rgba(239, 68, 68, 0.15);
            background: rgba(0,0,0,0.25);
            border-radius: 0.75rem;
            padding: 0.2rem 0.5rem;
            border: 1px solid var(--tags-border-color);
        }
        .tagify__tag > div::before {
            border-radius: 999px;
            box-shadow: 0 0 0 var(--tag-inset-shadow-size) var(--tag-bg) inset;
        }
        /* Shield Icon for tags */
        .tagify__tag-text {
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }
        .shield-icon {
            width: 12px; height: 12px;
            fill: none; stroke: currentColor; stroke-width: 2;
            stroke-linecap: round; stroke-linejoin: round;
        }
    </style>
</head>
<body class="font-sans antialiased min-h-screen pb-12">
    
    <!-- Top Navigation -->
    <nav class="border-b border-dark-border bg-dark-800/80 backdrop-blur-md sticky top-0 z-50">
        <div class="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between">
            <div class="flex items-center gap-2">
                <div class="w-8 h-8 rounded bg-gradient-to-br from-[#6dd3ff] to-[#9b7bff] flex items-center justify-center font-bold text-dark-900 font-heading">U</div>
                <span class="font-heading font-bold text-xl text-white tracking-tight">Unknown Dish</span>
            </div>
            <div class="flex items-center gap-4">
                <a href="<%= request.getContextPath() %>/upload.jsp" class="btn-gradient px-5 py-2 rounded-lg font-bold text-sm">Analyze Food</a>
                <a href="<%= request.getContextPath() %>/login?logout=1" class="text-gray-400 hover:text-white text-sm font-medium transition-colors">Sign out</a>
            </div>
        </div>
    </nav>

    <div class="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 mt-8 space-y-6">
        
        <% if (request.getAttribute("error") != null) { %>
            <div class="p-4 rounded-xl bg-crimson-500/10 border border-crimson-500/30 text-crimson-400 text-sm">
                <%= request.getAttribute("error") %>
            </div>
        <% } %>
        <% if (request.getAttribute("message") != null) { %>
            <div class="p-4 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-400 text-sm">
                <%= request.getAttribute("message") %>
            </div>
        <% } %>

        <!-- Persona Dashboard -->
        <div class="glass-panel rounded-2xl p-6 sm:p-8 flex flex-col sm:flex-row items-center sm:items-start gap-6 relative overflow-hidden">
            <!-- Background Decoration -->
            <div class="absolute -right-20 -top-20 w-64 h-64 bg-emerald-500/10 rounded-full blur-3xl"></div>
            <!-- Avatar -->
<div class="relative">
    <div class="w-24 h-24 rounded-full bg-dark-700 border-2 border-emerald-500/50 p-1 overflow-hidden">

        <%
            String genderStr = profile.getGender() != null
                    ? profile.getGender().toLowerCase()
                    : "";

            String avatarUrl;

            // Encode email safely
            String seed = java.net.URLEncoder.encode(profile.getEmail(), "UTF-8");

            if ("female".equals(genderStr)) {

                // Female avatar
                avatarUrl =
                    "https://api.dicebear.com/7.x/lorelei/png?seed=" + seed;

            } else if ("male".equals(genderStr)) {

                // Male avatar
                avatarUrl =
                    "https://api.dicebear.com/7.x/micah/png?seed=" + seed;

            } else {

                // Default bot avatar
                avatarUrl =
                    "https://api.dicebear.com/7.x/bottts/png?seed=" + seed;
            }
        %>

        <img
            src="<%= avatarUrl %>"
            alt="Avatar"
            class="w-full h-full object-cover rounded-full"
            referrerpolicy="no-referrer"
        >
    </div>

    <!-- Active Badge -->
    <div class="absolute bottom-0 right-0 w-6 h-6 bg-emerald-500 rounded-full border-2 border-dark-800 flex items-center justify-center shadow-lg">

        <svg class="w-3 h-3 text-dark-900"
             fill="none"
             viewBox="0 0 24 24"
             stroke="currentColor">

            <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="3"
                d="M5 13l4 4L19 7">
            </path>

        </svg>
    </div>
</div>

            <!-- Info -->
            <div class="flex-1 text-center sm:text-left z-10">
                <h1 class="font-heading text-3xl font-bold text-white mb-1"><%= profile.getFirstName() %> <%= profile.getLastName() %></h1>
                <p class="text-gray-400 text-sm mb-4"><%= profile.getEmail() == null ? "" : profile.getEmail() %></p>
                
                <div class="flex flex-wrap justify-center sm:justify-start gap-4">
                    <div class="bg-dark-900 border border-dark-border rounded-xl px-4 py-2 flex items-center gap-3">
                        <div class="text-emerald-400"><svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"></path></svg></div>
                        <div>
                            <div class="text-xs text-gray-500 uppercase font-bold tracking-wider">Allergies</div>
                            <div class="font-bold text-lg leading-none"><%= allergyCount %></div>
                        </div>
                    </div>
                    <div class="bg-dark-900 border border-dark-border rounded-xl px-4 py-2 flex items-center gap-3">
                        <div class="text-amber-400"><svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"></path></svg></div>
                        <div>
                            <div class="text-xs text-gray-500 uppercase font-bold tracking-wider">Restrictions</div>
                            <div class="font-bold text-lg leading-none"><%= activeRestrictions %></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Health Profile Form -->
        <form method="post" action="<%= request.getContextPath() %>/health-book" class="glass-panel rounded-2xl p-6 sm:p-8">
            <div class="flex items-center gap-3 mb-6">
                <h2 class="font-heading text-2xl font-bold text-white">Rule-Engine Data</h2>
                <span class="text-xs font-bold bg-blue-500/20 text-blue-400 px-2 py-1 rounded-md border border-blue-500/30">Local SQLite</span>
            </div>
            
            <p class="text-gray-400 text-sm mb-8">
                The items below actively configure the analysis engine. We will cross-check all scanned food against these specific inputs.
            </p>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                <div>
                    <label for="phone" class="block text-sm font-medium text-gray-300 mb-2">Phone</label>
                    <input id="phone" name="phone" type="text" value="<%= profile.getPhone() == null ? "" : profile.getPhone() %>" class="input-dark w-full px-4 py-2.5 rounded-xl">
                </div>
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label for="age" class="block text-sm font-medium text-gray-300 mb-2">Age</label>
                        <input id="age" name="age" type="number" min="0" max="130" step="1" value="<%= profile.getAge() == null ? "" : profile.getAge() %>" class="input-dark w-full px-4 py-2.5 rounded-xl">
                    </div>
                    <div>
                        <label for="gender" class="block text-sm font-medium text-gray-300 mb-2">Gender</label>
                        <select id="gender" name="gender" class="input-dark w-full px-4 py-2.5 rounded-xl appearance-none">
                            <option value="" <%= profile.getGender() == null || profile.getGender().isEmpty() ? "selected" : "" %>>Prefer not to say</option>
                            <option value="female" <%= "female".equalsIgnoreCase(profile.getGender()) ? "selected" : "" %>>Female</option>
                            <option value="male" <%= "male".equalsIgnoreCase(profile.getGender()) ? "selected" : "" %>>Male</option>
                            <option value="nonbinary" <%= "nonbinary".equalsIgnoreCase(profile.getGender()) ? "selected" : "" %>>Non-binary</option>
                            <option value="other" <%= "other".equalsIgnoreCase(profile.getGender()) ? "selected" : "" %>>Other</option>
                        </select>
                    </div>
                </div>
            </div>

            <div class="space-y-6">
                <div>
                    <label for="allergies" class="block text-sm font-medium text-gray-300 mb-2 flex justify-between">
                        <span>Allergies</span>
                        <span class="text-xs text-emerald-400 flex items-center gap-1"><svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"></path></svg> Active Protection</span>
                    </label>
                    <!-- Tagify will convert this textarea into chips -->
                    <textarea id="allergies" name="allergies"><%= profile.getAllergies() == null ? "" : profile.getAllergies() %></textarea>
                </div>
                
                <div>
                    <label for="dietaryRestrictions" class="block text-sm font-medium text-gray-300 mb-2 flex justify-between">
                        <span>Dietary Restrictions</span>
                        <span class="text-xs text-amber-400 flex items-center gap-1"><svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"></path></svg> Active Monitoring</span>
                    </label>
                    <textarea id="dietaryRestrictions" name="dietaryRestrictions"><%= profile.getDietaryRestrictions() == null ? "" : profile.getDietaryRestrictions() %></textarea>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label for="medicalConditions" class="block text-sm font-medium text-gray-300 mb-2">Medical Conditions</label>
                        <textarea id="medicalConditions" name="medicalConditions" rows="3" class="input-dark w-full px-4 py-2.5 rounded-xl"><%= profile.getMedicalConditions() == null ? "" : profile.getMedicalConditions() %></textarea>
                    </div>
                    <div>
                        <label for="medications" class="block text-sm font-medium text-gray-300 mb-2">Medications</label>
                        <textarea id="medications" name="medications" rows="3" class="input-dark w-full px-4 py-2.5 rounded-xl"><%= profile.getMedications() == null ? "" : profile.getMedications() %></textarea>
                    </div>
                </div>

                <div>
                    <label for="healthNotes" class="block text-sm font-medium text-gray-300 mb-2">General Notes</label>
                    <textarea id="healthNotes" name="healthNotes" rows="3" class="input-dark w-full px-4 py-2.5 rounded-xl"><%= profile.getHealthNotes() == null ? "" : profile.getHealthNotes() %></textarea>
                </div>
            </div>

            <div class="mt-8 pt-6 border-t border-dark-border flex flex-wrap gap-4 items-center justify-between">
                <p class="text-xs text-gray-500 w-full sm:w-auto">Updates to your profile take effect immediately on your next scan.</p>
                <button class="btn-gradient px-8 py-3 rounded-xl font-bold text-sm" type="submit">Save Profile & Rules</button>
            </div>
        </form>

    </div>

    <script>
        // Custom Tag template to include the Shield SVG icon
        const shieldSVG = '<svg class="shield-icon text-emerald-400" viewBox="0 0 24 24"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path></svg>';
        
        function tagTemplate(tagData) {
            return `
                <tag title="\${tagData.value}" contenteditable='false' spellcheck='false' tabIndex="-1" class="\${this.settings.classNames.tag} \${tagData.class ? tagData.class : ""}" \${this.getAttributes(tagData)}>
                    <x title='' class='tagify__tag__removeBtn' role='button' aria-label='remove tag'></x>
                    <div>
                        <span class='tagify__tag-text'>\${shieldSVG} \${tagData.value}</span>
                    </div>
                </tag>
            `;
        }

        const tagifySettings = {
            templates: { tag: tagTemplate },
            delimiters: ",|\n",
            trim: true,
            originalInputValueFormat: valuesArr => valuesArr.map(item => item.value).join(', ')
        };

        // Initialize Tagify on textareas
        new Tagify(document.querySelector('#allergies'), tagifySettings);
        
        const dietSettings = Object.assign({}, tagifySettings);
        dietSettings.templates = {
            tag: function(tagData) {
                const amberShieldSVG = '<svg class="shield-icon text-amber-400" viewBox="0 0 24 24"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path></svg>';
                return `
                    <tag title="\${tagData.value}" contenteditable='false' spellcheck='false' tabIndex="-1" class="\${this.settings.classNames.tag} \${tagData.class ? tagData.class : ""}" \${this.getAttributes(tagData)}>
                        <x title='' class='tagify__tag__removeBtn' role='button' aria-label='remove tag'></x>
                        <div>
                            <span class='tagify__tag-text'>\${amberShieldSVG} \${tagData.value}</span>
                        </div>
                    </tag>
                `;
            }
        };
        new Tagify(document.querySelector('#dietaryRestrictions'), dietSettings);
    </script>
</body>
</html>
