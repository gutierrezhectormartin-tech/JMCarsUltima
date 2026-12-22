using Logica;
using Logica.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Modelo;
using WebAPI.Services;
using Microsoft.AspNetCore.Authorization;

namespace WebAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]

    public class UsuarioController : ControllerBase
    {
        private readonly ILogicaUsuario _logicaUsuario;
        private readonly IEmailService _servicioEmail;
        private readonly IConfiguration _configuracion;
        private readonly ITokenService _servicioToken;

        public UsuarioController(IEmailService servicioEmail, IConfiguration configuracion, ITokenService servicioToken)
        {
            _logicaUsuario = FabricaLogica.GetInstancia().GetLogicaUsuario();
            _servicioEmail = servicioEmail;
            _configuracion = configuracion;
            _servicioToken = servicioToken;
        }

        [AllowAnonymous]
        [HttpPost("login")]
        public IActionResult Login([FromBody] LoginRequest request)
        {
            if (request == null)
            {
                return BadRequest(new { mensaje = "Datos Invalidos" });
            }

            try
            {
                Usuario usuario = _logicaUsuario.Login(request.Email, request.Contrasena);
                if (usuario == null)
                {
                    return Unauthorized(new { mensaje = "Email o Contraseña incorrectos" });
                }

                usuario.Contrasena = null;
                string token = _servicioToken.GenerarToken(usuario);
                return Ok(new LoginRespuesta { Usuario = usuario, Token = token });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        //[HttpGet("existe-mail/{email}")] // esto es riesgo de seguridad, la logica llame directamente a la persistencia y no exponemos este endpoint
        //public IActionResult ExisteMail(string email)
        //{
        //    try
        //    {
        //        bool existe = _logicaUsuario.ExisteEmail(email);
        //        return Ok(new { existe });
        //    }
        //    catch (Exception ex)
        //    {
        //        return StatusCode(500, new { error = ex.Message });
        //    }
        //}

        [AllowAnonymous]
        [HttpPost("recuperar-contrasena")]
        public async Task<IActionResult> RecuperarContrasena([FromBody] string pEmail)
        {
            try
            {
                TokenRecuperacion token = _logicaUsuario.RecuperarContrasena(pEmail);

                if (token == null)
                {
                    return Ok(new { mensaje = "De existir el mail ingresado se enviarán instrucciones a su casilla." });
                }

                string urlWeb = _configuracion["Web:BaseUrl"] ?? throw new InvalidOperationException("Falta configurar Web:BaseUrl");
                string link = $"{urlWeb.TrimEnd('/')}/Usuario/ResetearContrasena?token={token.Token}";

                await _servicioEmail.EnviarCorreoRecuperacion(pEmail, "Usuario JMCars", link);

                return Ok(new { mensaje = "De existir el mail ingresado se enviarán instrucciones a su casilla." });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [AllowAnonymous]
        [HttpPost("resetear-contrasena")]
        public IActionResult ResetearContrasena([FromBody] ResetearContrasenaRequest request)
        {
            try
            {
                bool exito = _logicaUsuario.ResetearContrasena(request.Token, request.NuevaContrasena);

                if (!exito)
                {
                    return BadRequest(new { mensaje = "El enlace no es válido o está vencido" });
                }

                return Ok(new { mensaje = "Contraseña actualizada correctamente" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpPost("cambiar-contrasena")]
        public IActionResult CambiarContrasena([FromBody] CambiarContrasenaRequest request)
        {
            if (request == null)
            {
                return BadRequest(new { mensaje = "Datos Invalidos" });
            }
            try
            {
                _logicaUsuario.CambiarContrasena(User.ObtenerEmail(), request.ContrasenaActual, request.ContrasenaNueva);
                return Ok(new { mensaje = "Contraseña actualizada correctamente" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { mensaje = ex.Message });
            }
        }

        [Authorize(Roles = "Administrador")]
        [HttpGet("estado-verificador")]
        public IActionResult EstadoVerificador()
        {
            return Ok(new { funcionandoCorrectamente = VerificadorSolicitudesVencidasService.UltimaEjecucionExitosa });
        }

        //[HttpGet("generar-hashes")]
        //public IActionResult GenerarHashes()
        //{
        //    var contrasenas = new[]
        //    {
        //        "admin123", "juan123", "maria123", "carlos123", "ana123",
        //        "pedro123", "lucia123", "martin123", "vale123", "nico123",
        //        "sofia123", "diego123", "camila123", "fede123", "laura123"
        //    };

        //    var resultado = contrasenas.ToDictionary(pass => pass,pass => BCrypt.Net.BCrypt.HashPassword(pass));

        //    return Ok(resultado);
        //}


    }
    public class LoginRequest
    {
        public string Email { get; set; }
        public string Contrasena { get; set; }

    }

    public class LoginRespuesta
    {
        public Usuario Usuario { get; set; }
        public string Token { get; set; }

    }
    public class ResetearContrasenaRequest
    {
        public string Token { get; set; }
        public string? NuevaContrasena { get; set; }
    }

    public class CambiarContrasenaRequest
    {
        public string ContrasenaActual { get; set; }
        public string ContrasenaNueva { get; set; }
    }

}
