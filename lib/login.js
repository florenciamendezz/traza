/* Global Variable para que no se inicie automaticamente cuando se ha salido del sistema
 * pero sigue logueado en la cuenta de gmail */
var clicked = false;
var DOMINIO_INSTITUCIONAL = '@uarg.unpa.edu.ar';

function ClickLogin()
{
    clicked = true;
}

function esCorreoInstitucional(email)
{
    if (!email || typeof email !== 'string') {
        return false;
    }
    return email.trim().toLowerCase().endsWith(DOMINIO_INSTITUCIONAL);
}

function cerrarSesionGoogle()
{
    try {
        if (window.gapi && gapi.auth2) {
            var auth2 = gapi.auth2.getAuthInstance();
            if (auth2) {
                auth2.signOut();
            }
        }
    } catch (e) {
        // Silencioso si el SDK de Google aun no inicializo auth2
    }
}

function onSignIn(googleUser) {
    if (clicked) {
        var profile = googleUser.getBasicProfile();
        var email = profile ? profile.getEmail() : '';
        var authResp = (typeof googleUser.getAuthResponse === 'function') ? googleUser.getAuthResponse() : null;
        var idToken = (authResp && authResp.id_token) ? authResp.id_token : '';

        if (!esCorreoInstitucional(email)) {
            clicked = false;
            cerrarSesionGoogle();
            alert('Por favor elija un correo institucional (@uarg.unpa.edu.ar)');
            return;
        }

        if (!idToken) {
            clicked = false;
            cerrarSesionGoogle();
            alert('No se pudo obtener el token de autenticación de Google. Intente nuevamente.');
            return;
        }

        var url = '../app/index.php';
        $.redirectPost(url, {
            "email": email,
            "nombre": profile.getName(),
            "imagen": profile.getImageUrl(),
            "googleid": profile.getId(),
            "id_token": idToken
        });
    }
}

// jquery extend function
$.extend(
        {
            redirectPost: function (location, args)
            {
                var form = $('<form></form>');
                form.attr("method", "post");
                form.attr("action", location);

                $.each(args, function (key, value) {
                    var field = $('<input></input>');

                    field.attr("type", "hidden");
                    field.attr("name", key);
                    field.attr("value", value);

                    form.append(field);
                });
                $(form).appendTo('body').submit();
            }
        }
);
