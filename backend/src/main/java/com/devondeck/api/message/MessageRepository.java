package com.devondeck.api.message;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface MessageRepository extends JpaRepository<Message, Long> {
    List<Message> findByRecipientDeveloperIdOrderBySentAtDescIdDesc(Long recipientDeveloperId);
    Optional<Message> findByIdAndRecipientDeveloperId(Long id, Long recipientDeveloperId);

    long countBySenderOrganisationId(Long senderOrganisationId);

    long countByRecipientDeveloperIdAndReadFalse(Long recipientDeveloperId);

    @Query("""
            select count(distinct message.recipientDeveloperId)
            from Message message
            where message.senderOrganisationId = :organisationId
            """)
    long countDistinctRecipientsBySenderOrganisationId(@Param("organisationId") Long organisationId);
}
