package org.bic.agrihub.Service;

import org.springframework.web.multipart.MultipartFile;

public interface DocumentService {
    byte[] readImage(MultipartFile file);
}
