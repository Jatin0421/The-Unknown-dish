<%@ page import="com.unknowndish.model.Food" %>
<%@ page import="com.unknowndish.util.AdditiveRanking" %>
<%@ page import="com.unknowndish.util.AdditiveRanking.RankedAdditive" %>
<%@ page import="com.unknowndish.util.AdditiveRanking.RiskLevel" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    Food food = (Food) request.getAttribute("food");
    if (food == null) {
        response.sendRedirect(request.getContextPath() + "/health-book");
        return;
    }

    double pctCalories = (Double) request.getAttribute("pctCalories");
    double pctSugar = (Double) request.getAttribute("pctSugar");
    double pctFat = (Double) request.getAttribute("pctFat");
    double pctSodium = (Double) request.getAttribute("pctSodium");

    int transparencyScore = (Integer) request.getAttribute("transparencyScore");
    String honestyMeter = String.valueOf(request.getAttribute("honestyMeter"));
    String overallTone = String.valueOf(request.getAttribute("overallTone"));
    String nutritionBand = String.valueOf(request.getAttribute("nutritionBand"));
    double macroLoad = (Double) request.getAttribute("macroLoad");

    // Suppress warnings for lists
    @SuppressWarnings("unchecked") List<String> additives = (List<String>) request.getAttribute("additives");
    @SuppressWarnings("unchecked") List<String> ingredientSummary = (List<String>) request.getAttribute("ingredientSummary");
    @SuppressWarnings("unchecked") List<String> allergens = (List<String>) request.getAttribute("allergens");
    @SuppressWarnings("unchecked") List<String> personalAllergenNotes = (List<String>) request.getAttribute("personalAllergenNotes");
    @SuppressWarnings("unchecked") List<String> dietFlags = (List<String>) request.getAttribute("dietFlags");
    @SuppressWarnings("unchecked") List<String> chemicalLines = (List<String>) request.getAttribute("chemicalLines");
    @SuppressWarnings("unchecked") List<RankedAdditive> rankedAdditives = (List<RankedAdditive>) request.getAttribute("rankedAdditives");
    @SuppressWarnings("unchecked") List<String> shortTerm = (List<String>) request.getAttribute("shortTerm");
    @SuppressWarnings("unchecked") List<String> longTerm = (List<String>) request.getAttribute("longTerm");
    @SuppressWarnings("unchecked") List<String> alternatives = (List<String>) request.getAttribute("alternatives");
    @SuppressWarnings("unchecked") List<String> nonConsumableAlternatives = (List<String>) request.getAttribute("nonConsumableAlternatives");

    String displayName = String.valueOf(session.getAttribute("displayName"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Unknown Dish - Results</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600&family=Outfit:wght@400;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script src="https://unpkg.com/@lottiefiles/lottie-player@latest/dist/lottie-player.js"></script>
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
        .btn-secondary { background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.14); color: white; transition: all 0.2s; }
        .btn-secondary:hover { background: rgba(255,255,255,0.1); }

        /* Flip Card for Chemicals */
        .flip-card { perspective: 1000px; cursor: pointer; height: 100px; }
        .flip-card-inner { position: relative; width: 100%; height: 100%; text-align: center; transition: transform 0.6s; transform-style: preserve-3d; }
        .flip-card.flipped .flip-card-inner { transform: rotateY(180deg); }
        .flip-card-front, .flip-card-back { position: absolute; width: 100%; height: 100%; backface-visibility: hidden; border-radius: 12px; display: flex; align-items: center; justify-content: center; padding: 10px; border: 1px solid var(--tw-colors-dark-border); }
        .flip-card-front { background: rgba(255,255,255,0.05); }
        .flip-card-back { background: rgba(109,211,255,0.15); transform: rotateY(180deg); color: #fff; font-size: 0.85rem; border-color: rgba(109,211,255,0.3); }

        /* Timeline */
        .timeline-container { border-left: 2px solid rgba(255,255,255,0.1); padding-left: 20px; margin-left: 10px; position: relative; }
        .timeline-item { position: relative; margin-bottom: 24px; }
        .timeline-item::before { content: ''; position: absolute; left: -26px; top: 4px; width: 10px; height: 10px; border-radius: 50%; background: #6dd3ff; box-shadow: 0 0 10px #6dd3ff; }
        .timeline-item.risk::before { background: #ef4444; box-shadow: 0 0 10px #ef4444; }

        /* Carousel */
        .carousel { display: flex; overflow-x: auto; gap: 16px; padding-bottom: 16px; scroll-snap-type: x mandatory; scrollbar-width: none; }
        .carousel::-webkit-scrollbar { display: none; }
        .carousel-item { scroll-snap-align: start; min-width: 280px; flex-shrink: 0; }
    </style>
</head>
<body class="font-sans antialiased min-h-screen pb-12">
    
    <nav class="border-b border-dark-border bg-dark-800/80 backdrop-blur-md sticky top-0 z-50">
        <div class="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between">
            <div class="flex items-center gap-2">
                <div class="w-8 h-8 rounded bg-gradient-to-br from-[#6dd3ff] to-[#9b7bff] flex items-center justify-center font-bold text-dark-900 font-heading">U</div>
                <span class="font-heading font-bold text-xl text-white tracking-tight">Unknown Dish</span>
            </div>
            <div class="flex items-center gap-4">
                <a href="<%= request.getContextPath() %>/upload.jsp" class="btn-gradient px-4 py-2 rounded-lg font-bold text-sm">New Scan</a>
                <a href="<%= request.getContextPath() %>/health-book" class="btn-secondary px-4 py-2 rounded-lg font-medium text-sm hidden sm:block">Health Book</a>
            </div>
        </div>
    </nav>

    <div class="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 mt-8 space-y-8">

        <% if (request.getAttribute("flashMessage") != null) { %>
            <div class="p-4 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-400 text-sm flex items-center gap-2">
                <svg class="w-4 h-4 shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path></svg>
                <%= request.getAttribute("flashMessage") %>
            </div>
        <% } %>

        <% if (request.getAttribute("analysisNote") != null) { %>
            <div class="p-4 rounded-xl bg-amber-500/10 border border-amber-500/30 text-amber-400 text-sm flex items-center gap-2">
                <svg class="w-4 h-4 shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                <%= request.getAttribute("analysisNote") %>
            </div>
        <% } %>

        <!-- Header -->
        <div class="flex flex-col items-center text-center mb-10">
            <div class="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-emerald-500/10 border border-emerald-500/30 text-emerald-400 text-xs font-bold uppercase tracking-wider mb-4">
                Analysis Complete
            </div>
            <h1 class="font-heading text-4xl sm:text-5xl font-extrabold text-white mb-2"><%= food.getName() %></h1>
            <p class="text-gray-400">Personalized for <%= displayName %></p>
        </div>

        <!-- Level 1: Nutritional Summary -->
        <div class="glass-panel rounded-2xl p-6 sm:p-8 relative overflow-hidden">
            <div class="absolute -right-20 -top-20 w-64 h-64 bg-blue-500/10 rounded-full blur-3xl"></div>
            
            <div class="flex flex-col md:flex-row items-center gap-8 mb-8">
                <!-- Speedometer -->
                <div class="w-full md:w-1/3 flex flex-col items-center">
                    <h3 class="font-heading text-xl font-bold text-white mb-2">Macro Load Index</h3>
                    <p class="text-xs text-gray-500 mb-4 text-center">Avg % Daily Values</p>
                    <div class="relative w-48 h-24">
                        <canvas id="speedometerChart"></canvas>
                        <div class="absolute bottom-0 w-full text-center">
                            <span class="text-3xl font-black text-white"><%= String.format("%.1f", macroLoad) %>%</span>
                        </div>
                    </div>
                    <div class="mt-4 px-4 py-1 rounded-full bg-dark-700 border border-dark-border text-sm font-bold text-gray-300">
                        Band: <span class="text-emerald-400"><%= nutritionBand %></span>
                    </div>
                </div>

                <!-- 4 Circular Gauges -->
                <div class="w-full md:w-2/3 grid grid-cols-2 sm:grid-cols-4 gap-4">
                    <div class="bg-dark-900/50 rounded-xl p-4 flex flex-col items-center border border-dark-border">
                        <div class="w-16 h-16 mb-2"><canvas id="gaugeCal"></canvas></div>
                        <span class="text-xs text-gray-400 uppercase font-bold tracking-wider">Calories</span>
                        <span class="text-lg font-bold text-white"><%= String.format("%.1f", food.getCalories()) %></span>
                    </div>
                    <div class="bg-dark-900/50 rounded-xl p-4 flex flex-col items-center border border-dark-border">
                        <div class="w-16 h-16 mb-2"><canvas id="gaugeSug"></canvas></div>
                        <span class="text-xs text-gray-400 uppercase font-bold tracking-wider">Sugar</span>
                        <span class="text-lg font-bold text-white"><%= String.format("%.1f", food.getSugar()) %>g</span>
                    </div>
                    <div class="bg-dark-900/50 rounded-xl p-4 flex flex-col items-center border border-dark-border">
                        <div class="w-16 h-16 mb-2"><canvas id="gaugeFat"></canvas></div>
                        <span class="text-xs text-gray-400 uppercase font-bold tracking-wider">Fat</span>
                        <span class="text-lg font-bold text-white"><%= String.format("%.1f", food.getFat()) %>g</span>
                    </div>
                    <div class="bg-dark-900/50 rounded-xl p-4 flex flex-col items-center border border-dark-border">
                        <div class="w-16 h-16 mb-2"><canvas id="gaugeSod"></canvas></div>
                        <span class="text-xs text-gray-400 uppercase font-bold tracking-wider">Sodium</span>
                        <span class="text-lg font-bold text-white"><%= String.format("%.1f", food.getSodium()) %>mg</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Level 2: Transparency -->
        <div class="grid grid-cols-1 md:grid-cols-2 gap-8">
            <div class="glass-panel rounded-2xl p-6 sm:p-8 flex flex-col items-center text-center">
                <h3 class="font-heading text-2xl font-bold text-white mb-2">The Trust Seal</h3>
                <p class="text-sm text-gray-400 mb-6">Based on transparency score (<%= transparencyScore %>/100)</p>
                
                <div class="w-40 h-40 mb-4 relative flex items-center justify-center">
                    <% if (transparencyScore >= 80) { %>
                        <div class="absolute inset-0 bg-emerald-500/20 rounded-full blur-xl"></div>
                        <svg class="w-32 h-32 text-emerald-400 relative z-10" fill="currentColor" viewBox="0 0 24 24"><path d="M12 2L3 5v6c0 5.55 3.84 10.74 9 12 5.16-1.26 9-6.45 9-12V5l-9-3zm-2 16l-4-4 1.41-1.41L10 15.17l6.59-6.59L18 10l-8 8z"/></svg>
                    <% } else if (transparencyScore >= 50) { %>
                        <div class="absolute inset-0 bg-amber-500/20 rounded-full blur-xl"></div>
                        <svg class="w-32 h-32 text-amber-400 relative z-10" fill="currentColor" viewBox="0 0 24 24"><path d="M12 2L3 5v6c0 5.55 3.84 10.74 9 12 5.16-1.26 9-6.45 9-12V5l-9-3zm0 14c-1.66 0-3-1.34-3-3s1.34-3 3-3 3 1.34 3 3-1.34 3-3 3z"/></svg>
                    <% } else { %>
                        <div class="absolute inset-0 bg-crimson-500/20 rounded-full blur-xl"></div>
                        <svg class="w-32 h-32 text-crimson-400 relative z-10" fill="currentColor" viewBox="0 0 24 24"><path d="M12 2L3 5v6c0 5.55 3.84 10.74 9 12 5.16-1.26 9-6.45 9-12V5l-9-3zm1 14h-2v-2h2v2zm0-4h-2V7h2v5z"/></svg>
                    <% } %>
                </div>
                
                <div class="text-xl font-bold text-white"><%= honestyMeter %></div>
            </div>

            <div class="glass-panel rounded-2xl p-6 sm:p-8">
                <h3 class="font-heading text-2xl font-bold text-white mb-2">Chemical Decoder</h3>
                <p class="text-sm text-gray-400 mb-6">Click a card to flip and decode</p>
                
                <div class="grid grid-cols-2 gap-4">
                    <% if (chemicalLines == null || chemicalLines.isEmpty()) { %>
                        <div class="col-span-2 text-gray-500 italic">No complex chemicals detected.</div>
                    <% } else { for (String line : chemicalLines) { 
                        String[] parts = line.split(":", 2);
                        String title = parts[0];
                        String desc = parts.length > 1 ? parts[1] : "Unknown additive";
                    %>
                        <div class="flip-card" onclick="this.classList.toggle('flipped')">
                            <div class="flip-card-inner">
                                <div class="flip-card-front flex-col">
                                    <svg class="w-6 h-6 text-[#6dd3ff] mb-2" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19.428 15.428a2 2 0 00-1.022-.547l-2.387-.477a6 6 0 00-3.86.517l-.318.158a6 6 0 01-3.86.517L6.05 15.21a2 2 0 00-1.806.547M8 4h8l-1 1v5.172a2 2 0 00.586 1.414l5 5c1.26 1.26.367 3.414-1.415 3.414H4.828c-1.782 0-2.674-2.154-1.414-3.414l5-5A2 2 0 009 10.172V5L8 4z"></path></svg>
                                    <span class="font-bold text-sm text-white truncate w-full px-2"><%= title %></span>
                                </div>
                                <div class="flip-card-back">
                                    <p class="text-xs leading-tight"><%= desc %></p>
                                </div>
                            </div>
                        </div>
                    <% } } %>
                </div>
            </div>
        </div>

        <!-- Level 3: Health Intelligence -->
        <div class="glass-panel rounded-2xl p-6 sm:p-8">
            <h2 class="font-heading text-3xl font-bold text-white mb-8 border-b border-dark-border pb-4">Health Intelligence</h2>
            
            <div class="grid grid-cols-1 lg:grid-cols-3 gap-8">
                
                <!-- Risk Timeline -->
                <div class="lg:col-span-1">
                    <h3 class="font-heading text-xl font-bold text-white mb-6 flex items-center gap-2">
                        <svg class="w-5 h-5 text-amber-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                        Risk Roadmap
                    </h3>
                    <div class="timeline-container">
                        <% if (shortTerm != null) { for (String s : shortTerm) { %>
                            <div class="timeline-item risk">
                                <span class="text-xs font-bold text-crimson-400 uppercase tracking-wider block mb-1">Immediate</span>
                                <p class="text-sm text-gray-300"><%= s %></p>
                            </div>
                        <% } } %>
                        <% if (longTerm != null) { for (String s : longTerm) { %>
                            <div class="timeline-item">
                                <span class="text-xs font-bold text-[#6dd3ff] uppercase tracking-wider block mb-1">Long-term</span>
                                <p class="text-sm text-gray-300"><%= s %></p>
                            </div>
                        <% } } %>
                        <% if ((shortTerm == null || shortTerm.isEmpty()) && (longTerm == null || longTerm.isEmpty())) { %>
                            <p class="text-sm text-gray-500 italic">No specific risk patterns detected based on rules.</p>
                        <% } %>
                    </div>
                </div>

                <!-- Analysis Summary -->
                <div class="lg:col-span-2 space-y-8">
                    
                    <!-- Allergens & Diet -->
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-6">
                        <div class="bg-dark-900/50 rounded-xl p-5 border border-dark-border">
                            <h4 class="font-bold text-emerald-400 mb-3 uppercase tracking-wider text-xs">Persona Matches</h4>
                            <ul class="space-y-2">
                                <% if (personalAllergenNotes != null && !personalAllergenNotes.isEmpty()) { 
                                    for (String g : personalAllergenNotes) { %>
                                    <li class="flex items-start gap-2 text-sm text-gray-300">
                                        <svg class="w-4 h-4 text-crimson-400 shrink-0 mt-0.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"></path></svg>
                                        <%= g %>
                                    </li>
                                <% } } else { %>
                                    <li class="text-sm text-gray-500 italic">No direct keyword overlap with your health book.</li>
                                <% } %>
                            </ul>
                        </div>
                        <div class="bg-dark-900/50 rounded-xl p-5 border border-dark-border">
                            <h4 class="font-bold text-[#6dd3ff] mb-3 uppercase tracking-wider text-xs">Diet Patterns</h4>
                            <ul class="space-y-2">
                                <% if (dietFlags != null && !dietFlags.isEmpty()) { 
                                    for (String g : dietFlags) { %>
                                    <li class="flex items-start gap-2 text-sm text-gray-300">
                                        <svg class="w-4 h-4 text-amber-400 shrink-0 mt-0.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                                        <%= g %>
                                    </li>
                                <% } } else { %>
                                    <li class="text-sm text-gray-500 italic">No diet flags triggered.</li>
                                <% } %>
                            </ul>
                        </div>
                    </div>

                    <!-- Additives Ranking -->
                    <div>
                        <h4 class="font-bold text-white mb-3">Detected Additives</h4>
                        <div class="flex flex-wrap gap-3">
                            <% if (rankedAdditives != null && !rankedAdditives.isEmpty()) { 
                                for (RankedAdditive ra : rankedAdditives) {
                                    String bg = "bg-emerald-500/10 border-emerald-500/30 text-emerald-400";
                                    if (ra.getLevel() == RiskLevel.MEDIUM) bg = "bg-amber-500/10 border-amber-500/30 text-amber-400";
                                    if (ra.getLevel() == RiskLevel.HIGH) bg = "bg-crimson-500/10 border-crimson-500/30 text-crimson-400";
                            %>
                                <div class="px-3 py-1.5 rounded-lg border <%= bg %> flex items-center gap-2 text-sm font-medium">
                                    <%= ra.getLabel() %>
                                    <span class="px-1.5 py-0.5 bg-dark-900 rounded text-[10px] uppercase font-bold"><%= ra.getLevel().name() %></span>
                                </div>
                            <% } } else { %>
                                <span class="text-gray-500 italic text-sm">No ranked additives found.</span>
                            <% } %>
                        </div>
                    </div>

                </div>
            </div>
        </div>

        <!-- Better Choice Carousel -->
        <div class="glass-panel rounded-2xl p-6 sm:p-8">
            <h2 class="font-heading text-2xl font-bold text-white mb-6">Alternative Suggestions</h2>
            
            <% if (alternatives == null || alternatives.isEmpty()) { %>
                <p class="text-gray-500 italic">No specific alternatives generated for this product.</p>
            <% } else { %>
                <div class="carousel">
                    <% for (String alt : alternatives) { %>
                        <div class="carousel-item bg-dark-900 border border-dark-border rounded-xl p-5 hover:border-emerald-500/50 transition-colors">
                            <div class="w-10 h-10 rounded-full bg-emerald-500/20 text-emerald-400 flex items-center justify-center mb-4">
                                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path></svg>
                            </div>
                            <h4 class="font-bold text-white mb-2 text-sm leading-tight"><%= alt %></h4>
                            <p class="text-xs text-emerald-400 font-medium">+ Healthier Choice</p>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>

        <!-- Lifestyle Alternatives Carousel -->
        <div class="glass-panel rounded-2xl p-6 sm:p-8">
            <h2 class="font-heading text-2xl font-bold text-white mb-6">Lifestyle Alternatives (Non-Consumable)</h2>
            
            <% if (nonConsumableAlternatives == null || nonConsumableAlternatives.isEmpty()) { %>
                <p class="text-gray-500 italic">No specific lifestyle alternatives generated for this product.</p>
            <% } else { %>
                <div class="carousel">
                    <% for (String alt : nonConsumableAlternatives) { %>
                        <div class="carousel-item bg-dark-900 border border-dark-border rounded-xl p-5 hover:border-amber-500/50 transition-colors">
                            <div class="w-10 h-10 rounded-full bg-amber-500/20 text-amber-400 flex items-center justify-center mb-4">
                                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 3v1m0 16v1m9-9h-1M4 12H3m15.364 6.364l-.707-.707M6.343 6.343l-.707-.707m12.728 0l-.707.707M6.343 17.657l-.707.707M16 12a4 4 0 11-8 0 4 4 0 018 0z"></path></svg>
                            </div>
                            <h4 class="font-bold text-white mb-2 text-sm leading-tight"><%= alt %></h4>
                            <p class="text-xs text-amber-400 font-medium">+ Eco/Lifestyle Choice</p>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>

        <!-- Feedback & Raw Data -->
        <div class="grid grid-cols-1 md:grid-cols-2 gap-8">
            <div class="glass-panel rounded-2xl p-6 sm:p-8">
                <h3 class="font-heading text-xl font-bold text-white mb-4">Provide Feedback</h3>
                <form method="post" action="<%= request.getContextPath() %>/feedback" class="space-y-4">
                    <input type="hidden" name="foodId" value="<%= food.getId() %>">
                    <div>
                        <select name="rating" required class="input-dark w-full px-4 py-2.5 rounded-xl text-sm appearance-none">
                            <option value="" selected disabled>Rate accuracy (1-5)</option>
                            <option value="5">5 — Excellent</option>
                            <option value="4">4 — Good</option>
                            <option value="3">3 — Fair</option>
                            <option value="2">2 — Poor</option>
                            <option value="1">1 — Inaccurate</option>
                        </select>
                    </div>
                    <div>
                        <textarea name="comment" placeholder="What felt useful? What was confusing?" class="input-dark w-full px-4 py-2.5 rounded-xl text-sm" rows="3"></textarea>
                    </div>
                    <button type="submit" class="w-full btn-secondary py-2.5 rounded-xl text-sm font-bold">Submit Feedback</button>
                </form>
            </div>
            
            <div class="glass-panel rounded-2xl p-6 sm:p-8 flex flex-col">
                <h3 class="font-heading text-xl font-bold text-white mb-4">Raw Ingredient Text</h3>
                <div class="flex-1 bg-dark-900 border border-dark-border rounded-xl p-4 overflow-y-auto max-h-[200px]">
                    <pre class="font-mono text-xs text-gray-400 whitespace-pre-wrap"><%= food.getIngredients() == null ? "No text provided." : food.getIngredients() %></pre>
                </div>
            </div>
        </div>

    </div>

    <!-- Chart.js Render Logic -->
    <script>
        Chart.defaults.color = '#9fb0d0';
        Chart.defaults.font.family = 'Inter';

        // Speedometer Chart
        const loadCtx = document.getElementById('speedometerChart').getContext('2d');
        const macroVal = <%= macroLoad %>;
        new Chart(loadCtx, {
            type: 'doughnut',
            data: {
                datasets: [{
                    data: [macroVal, 100 - macroVal],
                    backgroundColor: ['#6dd3ff', 'rgba(255,255,255,0.05)'],
                    borderWidth: 0,
                    circumference: 180,
                    rotation: 270
                }]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                cutout: '80%', plugins: { tooltip: { enabled: false } }
            }
        });

        // Small Gauges Function
        function createMiniGauge(id, val, color) {
            new Chart(document.getElementById(id).getContext('2d'), {
                type: 'doughnut',
                data: {
                    datasets: [{
                        data: [val, Math.max(0, 100 - val)],
                        backgroundColor: [color, 'rgba(255,255,255,0.05)'],
                        borderWidth: 0
                    }]
                },
                options: {
                    responsive: true, maintainAspectRatio: false,
                    cutout: '75%', plugins: { tooltip: { enabled: false } }
                }
            });
        }

        createMiniGauge('gaugeCal', <%= pctCalories %>, '#9b7bff');
        createMiniGauge('gaugeSug', <%= pctSugar %>, '#fbbf24');
        createMiniGauge('gaugeFat', <%= pctFat %>, '#ef4444');
        createMiniGauge('gaugeSod', <%= pctSodium %>, '#6dd3ff');
    </script>
</body>
</html>
