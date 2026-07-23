import { defineConfig } from 'vite';
import laravel from 'laravel-vite-plugin';
import { bunny } from 'laravel-vite-plugin/fonts';
import tailwindcss from '@tailwindcss/vite';

export default defineConfig({
    plugins: [
        laravel({
            input: ['resources/css/app.css',
                'resources/css/fonts.css',
                'resources/css/home.css', 
                'resources/css/login_portero.css', 
                'resources/css/login_administrador.css',
                'resources/css/portero.css',
                'resources/js/app.js',
                'resources/js/driver_home.js',
                'resources/js/driver_portero.js',

            ],
            refresh: true,
            fonts: [
                bunny('Instrument Sans', {
                    weights: [400, 500, 600],
                }),
            ],
        }),
        tailwindcss(),
    ],
    server: {
        watch: {
            ignored: ['**/storage/framework/views/**'],
        },
    },
});


