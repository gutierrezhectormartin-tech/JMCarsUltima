using System.Net.Http.Headers;
using System.Net.Http.Json;

namespace JMCarsWeb.Services
{
    public class ImagenService
    {
        private readonly string _urlBase;
        private readonly HttpClient _httpClient;

        public ImagenService(IConfiguration configuration, IHttpClientFactory httpClientFactory)
        {
            string? url = configuration["ApiSettings:PublicUrl"];
            if(string.IsNullOrWhiteSpace(url))
            {
                url = configuration["ApiSettings:BaseUrl"];
            }
            _urlBase = url!.TrimEnd('/');
            _httpClient = httpClientFactory.CreateClient("JMCarsAPI");
        }

        public string Url(string ruta)
        {
            return _urlBase + "/" + ruta.Replace("\\", "/").TrimStart('/');
        }

        public async Task<List<string>> Subir(List<IFormFile> fotos)
        {
            try
            {
                using MultipartFormDataContent contenido = new MultipartFormDataContent();

                foreach (IFormFile foto in fotos.Where(f => f.Length > 0))
                {
                    StreamContent archivo = new StreamContent(foto.OpenReadStream());
                    archivo.Headers.ContentType = new MediaTypeHeaderValue(foto.ContentType);
                    contenido.Add(archivo, "fotos", foto.FileName);
                }

                HttpResponseMessage respuesta = await _httpClient.PostAsync("api/imagen/subir", contenido);

                if (!respuesta.IsSuccessStatusCode)
                {
                    string error = await ErrorHelper.LeerMensajeError(respuesta, "No se pudieron subir las fotos");
                    throw new Exception(error);
                }

                RespuestaSubida? resultado = await respuesta.Content.ReadFromJsonAsync<RespuestaSubida>();
                return resultado?.Rutas ?? new List<string>();
            }
            catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException)
            {
                throw new Exception("No se pudieron subir las fotos: " + ex.Message);
            }
        }

        private class RespuestaSubida
        {
            public List<string> Rutas { get; set; } = new List<string>();
        }
    }
}
