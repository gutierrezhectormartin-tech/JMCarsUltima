using System.Collections.Concurrent;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using Microsoft.Maui.Storage;

namespace JMCarsApp.Services
{
    public class ImagenService
    {
        private readonly HttpClient _httpClient;
        private readonly ConcurrentDictionary<string, string> _cache = new ConcurrentDictionary<string, string>();

        public ImagenService(IHttpClientFactory httpClientFactory)
        {
            _httpClient = httpClientFactory.CreateClient("JMCarsAPI");
        }

        public async Task<string?> ObtenerDataUri(string pRuta)
        {
            string ruta = pRuta.Replace("\\", "/");

            if(_cache.TryGetValue(ruta, out string? guardada))
            {
                return guardada;
            }
            try
            {
                HttpResponseMessage respuesta = await _httpClient.GetAsync(ruta);
                if(!respuesta.IsSuccessStatusCode)
                {
                    return null;
                }
                byte[] bytes = await respuesta.Content.ReadAsByteArrayAsync();
                string tipo = respuesta.Content.Headers.ContentType?.MediaType ?? "image/jpeg";
                string dataUri = $"data:{tipo};base64, {Convert.ToBase64String(bytes)}";
                _cache[ruta] = dataUri;
                return dataUri;
            }

            catch (Exception)
            {
                return null;
            }
        }

        public async Task<List<string>> SubirFotos(List<FileResult> archivos)
        {
            using MultipartFormDataContent contenido = new MultipartFormDataContent();

            foreach(FileResult archivo in archivos)
            {
                Stream stream = await archivo.OpenReadAsync();
                StreamContent parte = new StreamContent(stream);
                parte.Headers.ContentType = new MediaTypeHeaderValue(archivo.ContentType ?? "image/jpeg");
                contenido.Add(parte, "fotos",archivo.FileName);
            }

            HttpResponseMessage respuesta = await _httpClient.PostAsync("api/imagen/subir", contenido);
            if(!respuesta.IsSuccessStatusCode)
            {
                throw new Exception(await ErrorHelper.LeerMensajeError(respuesta, "No se han podido subir las fotos"));
            }
            RespuestaSubida? resultado = await respuesta.Content.ReadFromJsonAsync<RespuestaSubida>();
            return resultado?.Rutas ?? new List<string>();

        }

        private record RespuestaSubida(List<string> Rutas);
    }
}
