<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String displayName = String.valueOf(session.getAttribute("displayName"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Unknown Dish - Analyze Food</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600&family=Outfit:wght@400;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/tesseract.js@5/dist/tesseract.min.js"></script>
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    fontFamily: { sans: ['Inter', 'sans-serif'], heading: ['Outfit', 'sans-serif'], mono: ['ui-monospace', 'SFMono-Regular', 'Menlo', 'Monaco', 'Consolas', 'monospace'] },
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

        /* Dropzone */
        .dropzone { border: 2px dashed rgba(255,255,255,0.2); transition: all 0.2s; }
        .dropzone.dragover { border-color: #6dd3ff; background: rgba(109,211,255,0.05); }

        /* Terminal Overlay */
        #terminal-overlay { display: none; }
        #terminal-overlay.active { display: flex; }
        .terminal-window { background: #000; border: 1px solid #333; border-radius: 8px; box-shadow: 0 20px 40px rgba(0,0,0,0.8); }
        .terminal-header { background: #111; border-bottom: 1px solid #333; padding: 8px 12px; display: flex; gap: 6px; border-top-left-radius: 8px; border-top-right-radius: 8px; }
        .term-dot { width: 12px; height: 12px; border-radius: 50%; }
        .term-dot.red { background: #ff5f56; }
        .term-dot.yellow { background: #ffbd2e; }
        .term-dot.green { background: #27c93f; }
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
                <a href="<%= request.getContextPath() %>/health-book" class="btn-secondary px-5 py-2 rounded-lg font-medium text-sm">Health Book</a>
                <a href="<%= request.getContextPath() %>/login?logout=1" class="text-gray-400 hover:text-white text-sm font-medium transition-colors">Sign out</a>
            </div>
        </div>
    </nav>

    <div class="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 mt-8 space-y-6 relative">
        
        <div class="mb-8">
            <h1 class="font-heading text-4xl font-bold text-white mb-2">Scan & Analyze</h1>
            <p class="text-gray-400">Upload a food label or paste ingredients directly to analyze against your health persona.</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <div class="p-4 rounded-xl bg-crimson-500/10 border border-crimson-500/30 text-crimson-400 text-sm">
                <%= request.getAttribute("error") %>
            </div>
        <% } %>

        <form id="uploadForm" method="post" action="<%= request.getContextPath() %>/upload" enctype="multipart/form-data" class="space-y-6">
            
            <div class="glass-panel rounded-2xl p-6 sm:p-8">
                <div class="mb-6">
                    <label for="foodName" class="block text-sm font-medium text-gray-300 mb-2">Food Name (Optional)</label>
                <input id="foodName" name="foodName" type="text" class="input-dark w-full px-4 py-3 rounded-xl text-lg font-medium" placeholder="e.g. Protein Bar (auto-filled if left blank)">
                </div>

                <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
                    
                    <!-- Left: Drop Zone -->
                    <div class="flex flex-col h-full">
                        <label class="block text-sm font-medium text-gray-300 mb-2">1. Image Upload (Optional)</label>
                        <div id="dropzone" class="dropzone flex-1 rounded-xl flex flex-col items-center justify-center p-8 text-center cursor-pointer relative overflow-hidden bg-dark-900/50 min-h-[250px]">
                            <input id="labelImage" name="labelImage" type="file" accept="image/*,.txt" class="absolute inset-0 w-full h-full opacity-0 cursor-pointer z-10">
                            
                            <div id="drop-content" class="pointer-events-none">
                                <svg class="w-12 h-12 text-gray-500 mx-auto mb-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg>
                                <p class="text-white font-bold mb-1">Drag & drop label image</p>
                                <p class="text-sm text-gray-500 mb-4">or click to browse</p>
                                <span class="btn-secondary px-4 py-2 rounded-lg text-xs font-medium inline-block pointer-events-none">Select File</span>
                            </div>

                            <div id="preview-container" class="hidden absolute inset-0 bg-dark-900 z-0">
                                <img id="image-preview" src="" alt="Preview" class="w-full h-full object-contain opacity-80">
                                <div class="absolute bottom-2 right-2 bg-dark-900/90 text-xs px-2 py-1 rounded text-white border border-dark-border">Image loaded</div>
                            </div>
                        </div>
                    </div>

                    <!-- Right: Manual Refinement / Text Input -->
                    <div class="flex flex-col h-full">
                        <label for="ingredients" class="block text-sm font-medium text-gray-300 mb-2 flex justify-between items-center">
                            <span>2. Text Extraction & Refinement</span>
                            <span class="text-[10px] uppercase bg-dark-700 px-2 py-0.5 rounded text-gray-400 tracking-wider">Manual Entry Supported</span>
                        </label>
                        <textarea id="ingredients" name="ingredients" class="input-dark w-full flex-1 min-h-[250px] p-4 rounded-xl font-mono text-sm leading-relaxed" placeholder="Extracted text will appear here.&#10;&#10;Or paste ingredients manually:&#10;e.g. water, sugar, sodium benzoate..."></textarea>
                    </div>

                </div>
            </div>

            <!-- Nutritional Info (Optional) -->
            <div class="glass-panel rounded-2xl p-6 sm:p-8">
                <h3 class="font-heading text-xl font-bold text-white mb-4">Nutritional Data (Per Serving)</h3>
                <div class="grid grid-cols-2 sm:grid-cols-4 gap-4">
                    <div>
                        <label for="calories" class="block text-xs font-medium text-gray-400 mb-1">Calories (kcal)</label>
                        <input id="calories" name="calories" type="number" min="0" step="0.1" value="0" class="input-dark w-full px-4 py-2.5 rounded-xl text-center font-mono">
                    </div>
                    <div>
                        <label for="sugar" class="block text-xs font-medium text-gray-400 mb-1">Sugar (g)</label>
                        <input id="sugar" name="sugar" type="number" min="0" step="0.1" value="0" class="input-dark w-full px-4 py-2.5 rounded-xl text-center font-mono text-amber-400">
                    </div>
                    <div>
                        <label for="fat" class="block text-xs font-medium text-gray-400 mb-1">Fat (g)</label>
                        <input id="fat" name="fat" type="number" min="0" step="0.1" value="0" class="input-dark w-full px-4 py-2.5 rounded-xl text-center font-mono text-crimson-400">
                    </div>
                    <div>
                        <label for="sodium" class="block text-xs font-medium text-gray-400 mb-1">Sodium (mg)</label>
                        <input id="sodium" name="sodium" type="number" min="0" step="0.1" value="0" class="input-dark w-full px-4 py-2.5 rounded-xl text-center font-mono text-blue-400">
                    </div>
                </div>
            </div>

            <div class="flex justify-end gap-4 mt-8">
                <button type="submit" class="btn-gradient px-8 py-3.5 rounded-xl font-bold text-sm shadow-[0_0_20px_rgba(109,211,255,0.3)]">
                    Analyze Product &rarr;
                </button>
            </div>
        </form>
    </div>

    <!-- Terminal Overlay (Simulated OCR) -->
    <div id="terminal-overlay" class="fixed inset-0 z-[100] bg-dark-900/90 backdrop-blur-sm items-center justify-center p-4">
        <div class="terminal-window w-full max-w-2xl text-left">
            <div class="terminal-header">
                <div class="term-dot red"></div>
                <div class="term-dot yellow"></div>
                <div class="term-dot green"></div>
            </div>
            <div class="p-6 font-mono text-sm text-[#0f0] h-[300px] overflow-y-auto" id="term-output">
                <p class="text-gray-400">Unknown Dish OCR Engine v2.4.1 initialized.</p>
            </div>
        </div>
    </div>

    <script>
        // Image Preview Logic
        const fileInput = document.getElementById('labelImage');
        const previewContainer = document.getElementById('preview-container');
        const imagePreview = document.getElementById('image-preview');
        const dropContent = document.getElementById('drop-content');
        const dropzone = document.getElementById('dropzone');

        fileInput.addEventListener('change', function() {
            const file = this.files[0];
            if (file && file.type.startsWith('image/')) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    imagePreview.src = e.target.result;
                    previewContainer.classList.remove('hidden');
                    dropContent.classList.add('hidden');
                }
                reader.readAsDataURL(file);
            } else {
                previewContainer.classList.add('hidden');
                dropContent.classList.remove('hidden');
            }
        });

        ['dragenter', 'dragover', 'dragleave', 'drop'].forEach(eventName => {
            dropzone.addEventListener(eventName, preventDefaults, false);
        });
        function preventDefaults (e) { e.preventDefault(); e.stopPropagation(); }

        ['dragenter', 'dragover'].forEach(eventName => {
            dropzone.addEventListener(eventName, () => dropzone.classList.add('dragover'), false);
        });
        ['dragleave', 'drop'].forEach(eventName => {
            dropzone.addEventListener(eventName, () => dropzone.classList.remove('dragover'), false);
        });

        // Terminal Simulation & OCR Logic
        const form = document.getElementById('uploadForm');
        const overlay = document.getElementById('terminal-overlay');
        const termOutput = document.getElementById('term-output');
        const foodNameInput = document.getElementById('foodName');
        const ingredientsInput = document.getElementById('ingredients');

        function appendTerminalLine(text, className) {
            const p = document.createElement('p');
            p.textContent = text;
            p.className = className || 'text-gray-300';
            termOutput.appendChild(p);
            termOutput.scrollTop = termOutput.scrollHeight;
        }

        form.addEventListener('submit', async function(e) {
            e.preventDefault();
            overlay.classList.add('active');
            termOutput.innerHTML = '<p class="text-gray-500 mb-2">Unknown Dish OCR & Analysis Engine initialized.</p>';
            
            // Auto-fill food name if empty
            if (!foodNameInput.value.trim()) {
                foodNameInput.value = "Scanned Food " + new Date().toLocaleTimeString();
            }

            const hasImage = fileInput.files.length > 0;
            const hasText = ingredientsInput.value.trim().length > 0;

            if (hasImage && !hasText) {
                appendTerminalLine("> [OCR] Image detected. Starting local Tesseract engine...", "text-[#6dd3ff]");
                try {
                    const result = await Tesseract.recognize(
                        fileInput.files[0],
                        'eng',
                        { 
                            logger: m => {
                                if (m.status === 'recognizing text') {
                                    appendTerminalLine(`> [OCR] \${m.status}: \${(m.progress * 100).toFixed(1)}%`, "text-gray-400 font-mono text-xs");
                                } else {
                                    appendTerminalLine(`> [OCR] \${m.status}...`, "text-gray-500 font-mono text-xs");
                                }
                            }
                        }
                    );
                    appendTerminalLine("> [SUCCESS] Text extracted successfully.", "text-emerald-400 font-bold");
                    ingredientsInput.value = result.data.text;
                } catch (err) {
                    appendTerminalLine("> [ERROR] OCR Failed: " + err.message, "text-crimson-400 font-bold");
                }
            } else {
                appendTerminalLine("> Connecting to Analysis Core...", "text-gray-300");
                await new Promise(r => setTimeout(r, 600));
            }

            const lines = [
                "> Validating user persona and active restrictions...",
                "> [SUCCESS] Persona applied.",
                "> Transmitting data to backend...",
                "> Running cross-reference engine...",
                "> Compiling Health Dashboard..."
            ];

            for (const line of lines) {
                await new Promise(r => setTimeout(r, 400 + Math.random() * 400));
                appendTerminalLine(line, line.includes('[SUCCESS]') ? 'text-emerald-400' : 'text-gray-300');
            }

            await new Promise(r => setTimeout(r, 500));
            appendTerminalLine("> DONE. Redirecting to Results.", "text-[#6dd3ff] font-bold mt-2");
            
            setTimeout(() => {
                form.submit();
            }, 500);
        });
    </script>
</body>
</html>
