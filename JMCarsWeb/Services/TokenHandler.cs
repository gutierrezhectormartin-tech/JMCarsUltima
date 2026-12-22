using System.Net;
using System.Net.Http.Headers;

namespace JMCarsWeb.Services
{
    public class TokenHandler : DelegatingHandler
    {
        private readonly IHttpContextAccessor _httpContextAccessor;

        public TokenHandler(IHttpContextAccessor httpContextAccessor)
        {
            _httpContextAccessor = httpContextAccessor;
        }

        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            HttpContext? contexto = _httpContextAccessor.HttpContext;

            string? token = contexto?.Session.GetString("Token");

            if(!string.IsNullOrEmpty(token))
            {
                request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);
            }

            HttpResponseMessage respuesta = await base.SendAsync(request, cancellationToken);
            bool esLogin = request.RequestUri != null && request.RequestUri.AbsolutePath.EndsWith("api/Usuario/login", StringComparison.OrdinalIgnoreCase);

            if(!string.IsNullOrEmpty(token) && respuesta.StatusCode == HttpStatusCode.Unauthorized && !esLogin)
            {
                contexto!.Items["SesionVencida"] = true;
            }

            return respuesta;
        }
    }
}
