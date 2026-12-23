package com.eticaret;

import com.eticaret.config.AdminGuard;
import com.eticaret.model.RecommendationItem;
import com.eticaret.repository.CatalogRepository;
import com.eticaret.repository.CatalogRepository.RecommendationCandidate;
import com.eticaret.service.RecommendationService;
import org.junit.jupiter.api.Test;
import org.springframework.mock.env.MockEnvironment;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.web.server.ResponseStatusException;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class BackendCoreTest {

    @Test
    void recommendationServiceRanksAndExplainsProducts() {
        CatalogRepository mockRepo = mock(CatalogRepository.class);
        when(mockRepo.findRecommendationCandidates(null, new BigDecimal("20000"), null, 1))
                .thenReturn(List.of(
                        new RecommendationCandidate(
                                13, 4, "Klavye & Mouse", "Redragon K552", "Redragon",
                                new BigDecimal("1450.00"), 25, "Mekanik klavye",
                                89, "Hızlı tepkili oyuncu klavyesi.", "Oyun", List.of()
                        ),
                        new RecommendationCandidate(
                                6, 2, "Masaüstü Bilgisayar", "GameGaraj Nova RTX 3060", "GameGaraj",
                                new BigDecimal("19800.00"), 10, "Hazır oyun sistemi",
                                93, "RTX 3060 ile akıcı 1080p oyun performansı.", "Oyun", List.of()
                        )
                ));

        RecommendationService service = new RecommendationService(mockRepo);
        List<RecommendationItem> result = service.recommend(null, new BigDecimal("20000"), null, 1);

        assertEquals(2, result.size());
        assertEquals(6, result.getFirst().productId());
        assertTrue(result.getFirst().matchScore() > result.get(1).matchScore());
        assertTrue(result.getFirst().recommendationReason().contains("Oyun için uygun"));
        assertTrue(result.getFirst().recommendationReason().contains("20.000 TL"));
    }

    @Test
    void adminGuardAllowsOnlyDevProfileOnLocalhost() {
        MockEnvironment devEnv = new MockEnvironment();
        devEnv.setActiveProfiles("dev");
        AdminGuard guard = new AdminGuard(true, devEnv);

        MockHttpServletRequest localReq = new MockHttpServletRequest();
        localReq.setRemoteAddr("127.0.0.1");
        localReq.setServerName("localhost");
        assertTrue(guard.isAllowed(localReq));

        MockHttpServletRequest remoteReq = new MockHttpServletRequest();
        remoteReq.setRemoteAddr("192.168.1.50");
        remoteReq.setServerName("192.168.1.50");
        assertFalse(guard.isAllowed(remoteReq));
        assertThrows(ResponseStatusException.class, () -> guard.requireAllowed(remoteReq));

        MockEnvironment prodEnv = new MockEnvironment();
        AdminGuard prodGuard = new AdminGuard(false, prodEnv);
        assertFalse(prodGuard.isAllowed(localReq));
    }
}
