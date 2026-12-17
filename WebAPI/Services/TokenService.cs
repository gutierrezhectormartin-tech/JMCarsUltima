using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using Modelo;
using System.Security.Claims;
using System.Text;

namespace WebAPI.Services
{
    public class TokenService : ITokenService
    {
        private readonly IConfiguration _configuracion;

        public TokenService(IConfiguration configuracion)
        {
            _configuracion = configuracion;
        }

        public string GenerarToken(Usuario pUsuario)
        {
            List<Claim> claims = new List<Claim>
            {
                new Claim(ClaimTypes.NameIdentifier, pUsuario.IdUsuario.ToString()),
                new Claim(ClaimTypes.Email, pUsuario.Email),
                new Claim(ClaimTypes.Name, pUsuario.NombreCompleto),
                new Claim(ClaimTypes.Role, NombreRol(pUsuario)),
                new Claim("IdRol", ((int)pUsuario.RolUsu).ToString())
            };

            SymmetricSecurityKey clave = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_configuracion["Jwt:Key"]!));
            SigningCredentials credenciales = new SigningCredentials(clave, SecurityAlgorithms.HmacSha256);
            int minutos = int.Parse(_configuracion["Jwt:MinutosVigencia"]!);

            SecurityTokenDescriptor descriptor = new SecurityTokenDescriptor
            {
                Subject = new ClaimsIdentity(claims),
                Issuer = _configuracion["Jwt:Issuer"],
                Audience = _configuracion["Jwt:Audience"],
                Expires = DateTime.UtcNow.AddMinutes(minutos),
                SigningCredentials = credenciales
            };

            return new JsonWebTokenHandler().CreateToken(descriptor);
        }

        private static string NombreRol(Usuario pUsuario)
        {
            return (int)pUsuario.RolUsu switch
            {
                1 => "Administrador",
                2 => "Escribano",
                3 => "Cliente",
                _ => "Desconocido"
            };
        }
    }
}
