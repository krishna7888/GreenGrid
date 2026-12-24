document.addEventListener("DOMContentLoaded", function () {

    // Application health elements
    const healthElement = document.getElementById("app-health");
    const systemHealthElement = document.getElementById("system-health");

    // Check Flask application health
    async function checkApplicationHealth() {

        try {
            const response = await fetch("/health", {
                cache: "no-store"
            });

            const data = await response.json();

            if (response.ok && data.status === "healthy") {

                healthElement.textContent = "● Healthy";
                healthElement.className = "health-status healthy";

                systemHealthElement.textContent = "Healthy";
                systemHealthElement.className = "healthy";

            } else {

                healthElement.textContent = "● Unhealthy";
                healthElement.className = "health-status unhealthy";

                systemHealthElement.textContent = "Unhealthy";
                systemHealthElement.className = "unhealthy";

            }

        } catch (error) {

            console.error("Health check failed:", error);

            healthElement.textContent = "● Unavailable";
            healthElement.className = "health-status unhealthy";

            systemHealthElement.textContent = "Unavailable";
            systemHealthElement.className = "unhealthy";
        }
    }


    // Set solar facility generation progress bars
    function updateProgressBars() {

        const progressBars = document.querySelectorAll(".progress-bar");

        progressBars.forEach(function (bar) {

            const value = Number(bar.dataset.progress);

            if (Number.isFinite(value)) {

                const safeValue = Math.max(
                    0,
                    Math.min(100, value)
                );

                bar.style.width = safeValue + "%";

            } else {

                bar.style.width = "0%";

            }

        });
    }


    // Initialize dashboard
    updateProgressBars();

    checkApplicationHealth();

    // Recheck application health every 30 seconds
    setInterval(checkApplicationHealth, 30000);

});