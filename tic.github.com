<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Evaluación de Perfil Profesional</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#4F46E5',
                        secondary: '#10B981',
                        dark: '#1E293B'
                    }
                }
            }
        }
    </script>
    <style>
        .fade-in {
            animation: fadeIn 0.4s ease-in-out;
        }
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(8px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .option-btn {
            transition: all 0.2s ease;
        }
        .option-btn:hover {
            transform: translateX(5px);
        }
    </style>
</head>
<body class="bg-slate-50 text-slate-800 font-sans min-h-screen flex flex-col items-center justify-center p-4">

    <!-- Navegación -->
    <nav class="w-full absolute top-0 left-0 p-6">
        <button onclick="window.history.back()" class="text-slate-500 hover:text-primary transition flex items-center gap-2 font-medium">
            <i class="fas fa-chevron-left text-xs"></i> Volver al sitio principal
        </button>
    </nav>

    <!-- Contenedor del Test -->
    <div class="max-w-2xl w-full bg-white rounded-3xl shadow-2xl overflow-hidden border border-slate-100">
        
        <!-- Pantalla de Bienvenida -->
        <div id="start-screen" class="p-8 md:p-12 text-center fade-in">
            <div class="inline-flex items-center justify-center w-16 h-16 bg-indigo-50 rounded-2xl text-primary text-3xl mb-6">
                <i class="fas fa-clipboard-check"></i>
            </div>
            <h1 class="text-3xl font-extrabold text-dark mb-4 leading-tight">Test de Aptitud y Nivel profesional</h1>
            <p class="text-slate-600 mb-8 text-lg">Hemos diseñado 15 preguntas clave para identificar tu punto de partida y asegurarnos de que este programa sea la inversión correcta para tu futuro.</p>
            
            <div class="grid grid-cols-2 gap-4 mb-8 text-left">
                <div class="flex items-center gap-3 p-3 bg-slate-50 rounded-xl">
                    <i class="fas fa-clock text-primary"></i>
                    <span class="text-sm font-medium">3-5 minutos</span>
                </div>
                <div class="flex items-center gap-3 p-3 bg-slate-50 rounded-xl">
                    <i class="fas fa-chart-line text-primary"></i>
                    <span class="text-sm font-medium">Análisis de nivel</span>
                </div>
            </div>

            <button onclick="startQuiz()" class="w-full sm:w-auto bg-primary hover:bg-indigo-700 text-white font-bold py-4 px-10 rounded-2xl transition duration-300 shadow-lg shadow-indigo-200">
                Iniciar Evaluación Gratuita
            </button>
        </div>

        <!-- Pantalla de Preguntas -->
        <div id="question-screen" class="p-8 md:p-12 hidden">
            <div class="mb-10">
                <div class="flex justify-between items-end mb-3">
                    <div>
                        <span class="text-primary font-bold text-xs uppercase tracking-wider">Progreso de evaluación</span>
                        <h4 class="text-dark font-bold">Pregunta <span id="current-q-num">1</span> de 15</h4>
                    </div>
                    <span id="progress-percent" class="text-slate-400 font-bold text-sm italic">0%</span>
                </div>
                <div class="w-full bg-slate-100 rounded-full h-3">
                    <div id="progress-bar" class="bg-primary h-3 rounded-full transition-all duration-500 ease-out" style="width: 0%"></div>
                </div>
            </div>

            <div class="fade-in">
                <h2 id="question-text" class="text-2xl font-bold text-dark mb-8 leading-snug">¿Cargando pregunta...?</h2>
                <div id="options-container" class="space-y-3">
                    <!-- Opciones dinámicas -->
                </div>
            </div>
        </div>

        <!-- Pantalla de Resultados -->
        <div id="result-screen" class="p-8 md:p-12 text-center hidden fade-in">
            <div class="w-20 h-20 bg-emerald-100 rounded-full flex items-center justify-center mx-auto mb-6 text-secondary text-4xl">
                <i class="fas fa-trophy"></i>
            </div>
            <h2 class="text-3xl font-extrabold text-dark mb-2">¡Evaluación Completada!</h2>
            <p id="result-desc" class="text-slate-600 mb-8">Estamos procesando tu perfil...</p>
            
            <div class="bg-indigo-50 p-6 rounded-2xl border border-indigo-100 mb-8 text-left">
                <h3 class="font-bold text-indigo-900 mb-3 flex items-center gap-2">
                    <i class="fas fa-rocket"></i> Hoja de ruta recomendada:
                </h3>
                <ul class="text-indigo-800 text-sm space-y-2" id="recommendations">
                    <li>- Inicio inmediato en el Módulo de Nivelación.</li>
                    <li>- Acceso a la comunidad de soporte VIP.</li>
                    <li>- Sesión de diagnóstico 1 a 1 incluida.</li>
                </ul>
            </div>

            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <button onclick="location.reload()" class="bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold py-4 px-6 rounded-2xl transition">
                    Repetir Test
                </button>
                <button onclick="alert('Redirigiendo a Inscripciones...')" class="bg-primary hover:bg-indigo-700 text-white font-bold py-4 px-6 rounded-2xl transition shadow-xl shadow-indigo-100">
                    Ver Plan de Estudios
                </button>
            </div>
        </div>

    </div>

    <script>
        const questions = [
            { q: "¿Cuál es tu nivel de conocimiento previo en esta área?", options: ["Principiante absoluto", "Intermedio (tengo bases)", "Avanzado (busco perfeccionamiento)"] },
            { q: "¿Cuál es tu objetivo principal al tomar este programa?", options: ["Conseguir un nuevo empleo", "Emprender un proyecto propio", "Ascender en mi posición actual"] },
            { q: "¿Cuánto tiempo diario puedes dedicar al estudio?", options: ["Menos de 1 hora", "De 1 a 3 horas", "Más de 3 horas"] },
            { q: "¿Qué tan cómodo te sientes utilizando herramientas digitales?", options: ["Poco cómodo", "Nivel usuario promedio", "Muy cómodo/Experto"] },
            { q: "¿Has intentado aprender sobre esto anteriormente?", options: ["Nunca, es mi primera vez", "Sí, de forma autodidacta", "Sí, realicé otros cursos"] },
            { q: "¿Qué es lo que más te motiva a aprender ahora?", options: ["Mejora salarial", "Crecimiento personal", "Necesidad laboral inmediata"] },
            { q: "¿Prefieres aprender solo o en grupo con otros alumnos?", options: ["Prefiero la autonomía total", "Me gusta el trabajo colaborativo", "Prefiero guía constante de un mentor"] },
            { q: "¿Cómo manejas los desafíos técnicos cuando algo no sale?", options: ["Me frustro fácilmente", "Busco en internet la solución", "Pregunto a expertos de inmediato"] },
            { q: "¿En cuánto tiempo esperas ver resultados tangibles?", options: ["En menos de 1 mes", "De 3 a 6 meses", "A largo plazo (1 año)"] },
            { q: "¿Qué dispositivo usas principalmente para estudiar?", options: ["Computadora de escritorio/Laptop", "Tablet o iPad", "Teléfono móvil"] },
            { q: "¿Te interesa obtener una certificación oficial al finalizar?", options: ["Es indispensable para mí", "Sería un buen complemento", "No es una prioridad ahora"] },
            { q: "¿Qué área te interesa más profundizar?", options: ["La parte técnica/práctica", "La estrategia y planificación", "La gestión y liderazgo"] },
            { q: "¿Cómo te enteraste de nosotros?", options: ["Redes sociales", "Recomendación de un conocido", "Buscando en Google"] },
            { q: "¿Cuentas con un espacio tranquilo para tus sesiones de estudio?", options: ["Sí, siempre", "A veces es complicado", "No, estudio donde puedo"] },
            { q: "¿Estás listo para comprometerte con tu transformación?", options: ["¡Totalmente listo!", "Tengo algunas dudas aún", "Quiero probar primero"] }
        ];

        let currentIdx = 0;

        function startQuiz() {
            document.getElementById('start-screen').classList.add('hidden');
            document.getElementById('question-screen').classList.remove('hidden');
            showQuestion();
        }

        function showQuestion() {
            const q = questions[currentIdx];
            const container = document.getElementById('options-container');
            
            document.getElementById('question-text').innerText = q.q;
            document.getElementById('current-q-num').innerText = currentIdx + 1;
            
            // Actualizar barra de progreso
            const progress = Math.round(((currentIdx) / questions.length) * 100);
            document.getElementById('progress-bar').style.width = `${progress}%`;
            document.getElementById('progress-percent').innerText = `${progress}%`;

            container.innerHTML = '';
            q.options.forEach(opt => {
                const btn = document.createElement('button');
                btn.className = 'option-btn w-full text-left p-5 rounded-2xl border-2 border-slate-100 hover:border-primary hover:bg-indigo-50 transition-all font-medium text-slate-700 flex justify-between items-center group';
                btn.innerHTML = `<span>${opt}</span><i class="fas fa-circle-check opacity-0 group-hover:opacity-100 text-primary transition-opacity"></i>`;
                btn.onclick = nextQuestion;
                container.appendChild(btn);
            });
        }

        function nextQuestion() {
            if (currentIdx < questions.length - 1) {
                currentIdx++;
                showQuestion();
            } else {
                // Final del test
                document.getElementById('progress-bar').style.width = `100%`;
                document.getElementById('progress-percent').innerText = `100%`;
                setTimeout(showResults, 400);
            }
        }

        function showResults() {
            document.getElementById('question-screen').classList.add('hidden');
            document.getElementById('result-screen').classList.remove('hidden');
            document.getElementById('result-desc').innerHTML = "Basado en tus 15 respuestas, hemos determinado que tienes un <strong>perfil de alto potencial</strong>. Estás en el momento ideal para comenzar el entrenamiento.";
        }
    </script>
</body>
</html>
