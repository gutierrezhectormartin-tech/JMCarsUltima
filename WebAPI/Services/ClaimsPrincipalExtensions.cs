using System.Runtime.CompilerServices;
using System.Security.Claims;

namespace WebAPI.Services
{
    public static class ClaimsPrincipalExtensions
    {
        public static int ObtenerIdUsuario(this ClaimsPrincipal pUsuario)
        {
            string? id = pUsuario.FindFirstValue(ClaimTypes.NameIdentifier);
            return int.Parse(id!);
        }

        public static string ObtenerRol(this ClaimsPrincipal pUsuario)
        {
            return pUsuario.FindFirstValue(ClaimTypes.Role)!;
        }

        public static string ObtenerEmail(this ClaimsPrincipal pUsuario)
        {
            return pUsuario.FindFirstValue(ClaimTypes.Email)!;
        }

        public static bool EsAdministrador(this ClaimsPrincipal pUsuario)
        {
            return pUsuario.ObtenerRol() == "Administrador";
        }

        public static int ObtenerIdRol(this ClaimsPrincipal pUsuario)
        {
            string? idRol = pUsuario.FindFirstValue("IdRol");
            return int.Parse(idRol!);
        }
    }
}
