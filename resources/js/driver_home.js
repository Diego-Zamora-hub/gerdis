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
                    description: "GERDIS es el sistema encargado de la gestión de equipos y recursos tecnológicos. Desde esta pantalla puedes elegir el tipo de acceso con el que ingresarás al sistema. Dependiendo del rol seleccionado estarán disponibles diferentes herramientas y funcionalidades.",
                    side: "bottom",
                    align: "center"
                }
            },
            {
                element: "#btnPortero",
                popover: {
                    title: "Acceso de Portería",
                    description: "Selecciona esta opción si eres el encargado del control de ingreso y salida de equipos tecnológicos. Este es el unico acceso para porteros. Puedes utilizar el atajo presionando la tecla <b>1</b> para ingreso rapido.",
                    side: "right"
                }
            },
            {
                element: "#btnAdministrador",
                popover: {
                    title: "Acceso Administrativo",
                    description: "Este módulo está destinado al personal autorizado para administrar el sistema. Desde aquí podrás gestionar usuarios, inventario, categorías, reportes, configuraciones y todas las funciones avanzadas de GERDIS. Para ingresar también puedes utilizar el atajo presionando la tecla <b>2</b> para ingreso rapido.",
                    side: "left"
                }
            }
        ]
    });

    // 4. Lanzamos el tour inmediatamente
    driverObj.drive();
});