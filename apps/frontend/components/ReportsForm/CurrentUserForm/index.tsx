import React, { useEffect } from 'react'
import { LinkBlock, LinkText, SelfReportBlock } from "../styled";
import { useAppDispatch, useAppSelector } from "../../../store/store";
import { createReport } from "../../../store/reports/thunk/create-report";
import { Excel } from "../../../assets/Excel";
import { handleClearReports } from "../../../store/reports";

export const CurrentUserForm = () => {
    const { currentUser } = useAppSelector(({ users }) => users)
    const { currentReport, isLoadingReport } = useAppSelector(({ reports }) => reports)

    const dispatch = useAppDispatch()

    useEffect(() => {
        if (currentUser && currentUser.id) {
            dispatch(createReport({
                studentId: currentUser.id
            }))
        }

        return () => {
            dispatch(handleClearReports())
        }
    }, [dispatch])

    return (
        <SelfReportBlock>
            {
                Boolean(isLoadingReport && currentReport && currentReport.reportFile && currentReport.reportFile.size && currentReport.reportFile.size !== 0 && currentReport.reportFileName) &&
                <a href={URL.createObjectURL(currentReport?.reportFile)} download={currentReport?.reportFileName}>
                    <LinkBlock>
                        <Excel />
                        <LinkText>{currentReport?.reportFileName}</LinkText>
                    </LinkBlock>
                </a>
            }
        </SelfReportBlock>
    )
}