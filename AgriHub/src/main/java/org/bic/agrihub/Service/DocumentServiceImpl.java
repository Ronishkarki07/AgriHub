package org.bic.agrihub.Service;

import org.bic.agrihub.exception.RestException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;

@Service
public class DocumentServiceImpl implements DocumentService {
    private static final long MAX_PIXELS = 20_000_000;

    @Override
    public byte[] readImage(MultipartFile file) {
        if (file == null || file.isEmpty() || file.getSize() > 5 * 1024 * 1024) {
            throw new RestException(HttpStatus.BAD_REQUEST, "Choose a non-empty image up to 5 MB");
        }
        try {
            byte[] bytes = file.getBytes();
            try (ImageInputStream input = ImageIO.createImageInputStream(new ByteArrayInputStream(bytes))) {
                var readers = ImageIO.getImageReaders(input);
                if (!readers.hasNext()) {
                    throw new RestException(HttpStatus.BAD_REQUEST, "Use a valid JPEG or PNG up to 20 megapixels");
                }
                checkImage(readers.next(), input);
            }
            return bytes;
        } catch (IOException exception) {
            throw new RestException(HttpStatus.BAD_REQUEST, "Cannot read image");
        }
    }

    private void checkImage(ImageReader reader, ImageInputStream input) throws IOException {
        try {
            reader.setInput(input);
            String format = reader.getFormatName();
            if (!format.equalsIgnoreCase("JPEG") && !format.equalsIgnoreCase("PNG")) {
                throw new RestException(HttpStatus.BAD_REQUEST, "Use a valid JPEG or PNG up to 20 megapixels");
            }
            long pixels = (long) reader.getWidth(0) * reader.getHeight(0);
            if (pixels > MAX_PIXELS) {
                throw new RestException(HttpStatus.BAD_REQUEST, "Use a valid JPEG or PNG up to 20 megapixels");
            }
            // Decode only after checking dimensions to catch corrupt uploads.
            reader.read(0);
        } finally {
            reader.dispose();
        }
    }
}
