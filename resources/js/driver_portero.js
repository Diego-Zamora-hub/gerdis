document.getElementById("helpTour").addEventListener("click", async () => {
    // 1. Cargamos el JS y el CSS de forma dinámica en segundo plano al hacer clic
    const { driver } = await import("driver.js");
    await import("driver.js/dist/driver.css");

    // 2. Opcional: Si necesitas que siga estando expuesto globalmente
    window.driver = driver;

    // 3. Inicializamos el objeto del tour solo en este momento
    const driverObj = driver({
        showProgress: true,
        animate: true,
        allowClose: true,
        overlayOpacity: 0.75,
        smoothScroll: true,
        nextBtnText: "Siguiente",
        prevBtnText: "Anterior",
        doneBtnText: "Comenzar",
        steps: [
            {
                element: "#titulo",
                popover: {
                    title: "Bienvenido a GERDIS",
                    description: "Hola, bienvenido al sistema GERDIS. Este es el panel de control para el personal de portería. Aquí podrás gestionar el ingreso y salida de equipos tecnológicos de manera eficiente y segura.",
                    side: "bottom",
                    align: "center"
                }
            },
            {
                element: "#subnav",
                popover: {
                    title: "Paginas de control",
                    description: "Estas son las secciones principales del sistema. Desde aquí podrás acceder a las funciones de escaneo, alertas, movimientos, registro manual e instrucciones.",
                    side: "right"
                }
            },
            {
                element: "#escaneo",
                popover: {
                    title: "Escaneo de código de barras",
                    description: "Esta es la sección donde podrás escanear los códigos de barras de los equipos tecnológicos. Asegúrate de tener el escáner conectado y listo para usar.",
                    side: "right"
                }
            },
            {
                element: "#alertas",
                popover: {
                    title: "Alertas",
                    description: "Esta es la sección donde podrás ver las alertas y notificaciones del sistema. Asegúrate de revisarlas regularmente para mantener el control sobre los eventos importantes.",
                    side: "right"
                }
            },
            {
                element: "#movimientos",
                popover: {
                    title: "Movimientos",
                    description: "Esta es la sección donde podrás ver el historial de movimientos de los equipos tecnológicos. Asegúrate de revisar este registro regularmente para mantener un control preciso sobre el inventario.",
                    side: "right"
                }
            },
            {
                element: "#registro-manual",
                popover: {
                    title: "Registro manual",
                    description: "Esta es la sección donde podrás registrar manualmente los equipos tecnológicos en caso de que no se pueda escanear u otro problema. Asegúrate de tener la información necesaria para completar el registro.",
                    side: "right"
                }
            },
            {
                element: "#instrucciones",
                popover: {
                    title: "Instrucciones",
                    description: "Esta es la sección donde podrás encontrar las instrucciones para el uso del sistema. Asegúrate de leerlas cuidadosamente para obtener el máximo provecho del sistema.",
                    side: "right"
                }
            },
            {
                element: "#scan-column",
                popover: {
                    title: "Estación de trabajo del escáner",
                    description: "Esta es la sección donde podrás escanear los códigos de barras de los equipos tecnológicos. Asegúrate de tener el escáner conectado y listo para usar.",
                    side: "right"
                }
            },
            {
                element: "#scanInput",
                popover: {
                    title: "Campo de escaneo",
                    description: "Este es el campo donde se ingresara automaticamente el código del equipo usando la pistola lectora de codigo de barras.",
                    side: "right"
                }
            },
            {
                element: "#monitor-column",
                popover: {
                    title: "Panel de control y monitoreo",
                    description: "Esta es la sección donde podrás visualizar el estado de los equipos tecnológicos y realizar el monitoreo necesario.",
                    side: "right"
                }
            },
            {
                element: "#kpiGrid",
                popover: {
                    title: "Tarjetas de informacion",
                    description: "Estos son los indicadores clave de rendimiento que te permiten monitorear el estado de los equipos tecnológicos.",
                    side: "right"
                }
            },
            {
                element: "#monitorTablePanel",
                popover: {
                    title: "Tabla de movimientos",
                    description: "Esta es la tabla donde se visualizan los movimientos recientes de los equipos tecnológicos.",
                    side: "left"
                }
            },
            
        ]
    });

    // 4. Lanzamos el tour inmediatamente
    driverObj.drive();
});