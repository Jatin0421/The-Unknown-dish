<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String userEmail = (String) session.getAttribute("email");
    if (userEmail == null || !userEmail.toLowerCase().equals("admin@admin.com")) {
        response.sendRedirect(request.getContextPath() + "/health-book");
        return;
    }

    Integer totalUsers = (Integer) request.getAttribute("totalUsers");
    Integer totalScans = (Integer) request.getAttribute("totalScans");
    String avgRating = (String) request.getAttribute("avgRating");

    List<Map<String, Object>> usersList = (List<Map<String, Object>>) request.getAttribute("usersList");
    List<Map<String, Object>> foodsList = (List<Map<String, Object>>) request.getAttribute("foodsList");
    List<Map<String, Object>> feedbackList = (List<Map<String, Object>>) request.getAttribute("feedbackList");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Unknown Dish - Admin Dashboard</title>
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
        body { background-color: #070b14; color: #e8eefc; }
        .glass-panel { background: #0b1220; border: 1px solid rgba(255,255,255,0.08); box-shadow: 0 18px 50px rgba(0,0,0,0.45); }
        .btn-gradient { background: linear-gradient(135deg, rgba(109,211,255,0.95), rgba(155,123,255,0.95)); color: #071018; transition: transform 0.2s, filter 0.2s; }
        .btn-gradient:hover { transform: translateY(-1px); filter: brightness(1.1); }
        .tab-btn { padding: 0.5rem 1rem; border-bottom: 2px solid transparent; color: #9ca3af; transition: all 0.2s; }
        .tab-btn.active { color: #6dd3ff; border-bottom-color: #6dd3ff; font-weight: 600; }
        .tab-btn:hover:not(.active) { color: white; }
        .tab-content { display: none; }
        .tab-content.active { display: block; animation: fadeIn 0.3s ease-out forwards; }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(5px); } to { opacity: 1; transform: translateY(0); } }
        
        table { width: 100%; border-collapse: separate; border-spacing: 0; }
        th { text-align: left; padding: 1rem; color: #9ca3af; font-size: 0.75rem; text-transform: uppercase; letter-spacing: 0.05em; font-weight: 600; border-bottom: 1px solid rgba(255,255,255,0.08); }
        td { padding: 1rem; font-size: 0.875rem; border-bottom: 1px solid rgba(255,255,255,0.03); }
        tr:hover td { background: rgba(255,255,255,0.02); }
    </style>
</head>
<body class="font-sans antialiased min-h-screen pb-12">
    
    <!-- Top Navigation -->
    <nav class="border-b border-dark-border bg-dark-800/80 backdrop-blur-md sticky top-0 z-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between">
            <div class="flex items-center gap-2">
                <div class="w-8 h-8 rounded bg-gradient-to-br from-[#6dd3ff] to-[#9b7bff] flex items-center justify-center font-bold text-dark-900 font-heading">U</div>
                <span class="font-heading font-bold text-xl text-white tracking-tight">Admin Console</span>
            </div>
            <div class="flex items-center gap-4">
                <a href="<%= request.getContextPath() %>/health-book" class="text-gray-400 hover:text-white text-sm font-medium transition-colors">Exit Admin</a>
            </div>
        </div>
    </nav>

    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 mt-8 space-y-8">
        
        <div class="flex items-center gap-3">
            <h1 class="font-heading text-3xl font-bold text-white">System Overview</h1>
            <span class="text-xs font-bold bg-amber-500/20 text-amber-400 px-2 py-1 rounded-md border border-amber-500/30 flex items-center gap-1">
                <svg class="w-3 h-3" fill="currentColor" viewBox="0 0 20 20"><path fill-rule="evenodd" d="M2.166 4.999A11.954 11.954 0 0010 1.944 11.954 11.954 0 0017.834 5c.11.65.166 1.32.166 2.001 0 5.225-3.34 9.67-8 11.317C5.34 16.67 2 12.225 2 7c0-.682.057-1.35.166-2.001zm11.541 3.708a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd"></path></svg>
                Admin Restricted
            </span>
        </div>

        <!-- KPI Cards -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
            <div class="glass-panel rounded-2xl p-6 relative overflow-hidden">
                <div class="absolute -right-10 -top-10 w-32 h-32 bg-blue-500/10 rounded-full blur-2xl"></div>
                <div class="text-sm text-gray-400 font-bold uppercase tracking-wider mb-2">Total Users</div>
                <div class="text-4xl font-heading font-bold text-white"><%= totalUsers %></div>
            </div>
            <div class="glass-panel rounded-2xl p-6 relative overflow-hidden">
                <div class="absolute -right-10 -top-10 w-32 h-32 bg-emerald-500/10 rounded-full blur-2xl"></div>
                <div class="text-sm text-gray-400 font-bold uppercase tracking-wider mb-2">Foods Scanned</div>
                <div class="text-4xl font-heading font-bold text-white"><%= totalScans %></div>
            </div>
            <div class="glass-panel rounded-2xl p-6 relative overflow-hidden">
                <div class="absolute -right-10 -top-10 w-32 h-32 bg-amber-500/10 rounded-full blur-2xl"></div>
                <div class="text-sm text-gray-400 font-bold uppercase tracking-wider mb-2">Avg Feedback</div>
                <div class="text-4xl font-heading font-bold text-white"><%= avgRating %> <span class="text-lg text-gray-500">/ 5.0</span></div>
            </div>
        </div>

        <!-- Data Tables -->
        <div class="glass-panel rounded-2xl overflow-hidden">
            <!-- Tabs -->
            <div class="flex border-b border-dark-border px-6 pt-4 gap-4">
                <button class="tab-btn active" onclick="switchTab('users')">Users Log</button>
                <button class="tab-btn" onclick="switchTab('scans')">Recent Scans</button>
                <button class="tab-btn" onclick="switchTab('feedback')">Feedback</button>
            </div>

            <!-- Users Tab -->
            <div id="tab-users" class="tab-content active p-0">
                <div class="overflow-x-auto">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Gender</th>
                                <th>Age</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (usersList != null && !usersList.isEmpty()) { 
                                for(Map<String, Object> u : usersList) { %>
                                <tr>
                                    <td class="text-gray-500">#<%= u.get("id") %></td>
                                    <td class="font-medium text-white"><%= u.get("name") %></td>
                                    <td class="text-gray-400"><%= u.get("email") %></td>
                                    <td class="text-gray-400 capitalize"><%= u.get("gender") == null ? "-" : u.get("gender") %></td>
                                    <td class="text-gray-400"><%= u.get("age") == null ? "-" : u.get("age") %></td>
                                </tr>
                            <% } } else { %>
                                <tr><td colspan="5" class="text-center text-gray-500 py-8">No users found.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Scans Tab -->
            <div id="tab-scans" class="tab-content p-0">
                <div class="overflow-x-auto">
                    <table>
                        <thead>
                            <tr>
                                <th>Scan ID</th>
                                <th>Product Name</th>
                                <th>Scanned By</th>
                                <th>Calories</th>
                                <th>Sugar (g)</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (foodsList != null && !foodsList.isEmpty()) { 
                                for(Map<String, Object> f : foodsList) { %>
                                <tr>
                                    <td class="text-gray-500">#<%= f.get("id") %></td>
                                    <td class="font-medium text-white"><%= f.get("name") %></td>
                                    <td class="text-gray-400"><%= f.get("email") %></td>
                                    <td class="text-emerald-400"><%= f.get("calories") %></td>
                                    <td class="text-amber-400"><%= f.get("sugar") %></td>
                                </tr>
                            <% } } else { %>
                                <tr><td colspan="5" class="text-center text-gray-500 py-8">No food scans found.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Feedback Tab -->
            <div id="tab-feedback" class="tab-content p-0">
                <div class="overflow-x-auto">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>User</th>
                                <th>Product</th>
                                <th>Rating</th>
                                <th>Comment</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (feedbackList != null && !feedbackList.isEmpty()) { 
                                for(Map<String, Object> fb : feedbackList) { %>
                                <tr>
                                    <td class="text-gray-500">#<%= fb.get("id") %></td>
                                    <td class="text-gray-400"><%= fb.get("email") %></td>
                                    <td class="text-gray-400"><%= fb.get("foodName") %></td>
                                    <td>
                                        <div class="flex items-center gap-1 text-amber-400">
                                            <span class="font-bold"><%= fb.get("rating") %></span>
                                            <svg class="w-3 h-3" fill="currentColor" viewBox="0 0 20 20"><path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"></path></svg>
                                        </div>
                                    </td>
                                    <td class="text-gray-300 max-w-xs truncate" title="<%= fb.get("comment") == null ? "" : fb.get("comment") %>">
                                        <%= fb.get("comment") == null || ((String)fb.get("comment")).isEmpty() ? "<span class='text-gray-600 italic'>No comment</span>" : fb.get("comment") %>
                                    </td>
                                </tr>
                            <% } } else { %>
                                <tr><td colspan="5" class="text-center text-gray-500 py-8">No feedback submitted yet.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

        </div>
    </div>

    <script>
        function switchTab(tabId) {
            document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
            document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
            
            event.target.classList.add('active');
            document.getElementById('tab-' + tabId).classList.add('active');
        }
    </script>
</body>
</html>
