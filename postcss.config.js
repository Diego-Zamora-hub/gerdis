import purgecss from '@fullhuman/postcss-purgecss';

const isProduction = process.env.NODE_ENV === 'production';

export default {
    plugins: [
        ...(isProduction 
            ? [
                purgecss({
                    content: [
                        './storage/framework/views/*.php',
                        './resources/views/**/*.blade.php',
                        './resources/**/*.js', // Esto es clave para que lea tu archivo del tour
                    ],
                    safelist: {
                        standard: [
                            'show', 'fade', 'collapsing', 'collapsed',
                            // Clases específicas de Driver.js que a veces se generan dinámicamente:
                            'driver-popover-open', 'driver-popover-navigation'
                        ],
                        // El greedy busca cualquier clase que EMPIECE por estas palabras y las salva por completo
                        greedy: [
                            /^modal-/, 
                            /^dropdown-/, 
                            /^nav-/, 
                            /^driver-/ // <--- Esto salva todo lo que venga en driver.css
                        ]
                    }
                })
              ]
            : []
        ),
    ],
};